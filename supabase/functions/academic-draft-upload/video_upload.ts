import { InvalidDraftVideo, verifyDraftMp4 } from "./mp4_content.ts";
import { UploadFailure } from "./upload_failure.ts";
import {
  deleteDraftVideoObjects,
  stagingBucket,
  targetBucket,
} from "./video_cleanup.ts";

const maxVideoBytes = 50 * 1024 * 1024;

type StorageContext = { url: string; serviceKey: string; id: string };
type Reservation = { ready: boolean; byte_count: number; sha256: string };

function parseReservation(entry: unknown): Reservation {
  if (
    !entry || typeof entry !== "object" || !("ready" in entry) ||
    typeof entry.ready !== "boolean" || !("byte_count" in entry) ||
    typeof entry.byte_count !== "number" ||
    !Number.isInteger(entry.byte_count) ||
    entry.byte_count < 1 || entry.byte_count > maxVideoBytes ||
    !("sha256" in entry) || typeof entry.sha256 !== "string" ||
    !/^[a-f0-9]{64}$/.test(entry.sha256)
  ) {
    throw new UploadFailure(503, "upload_unavailable");
  }
  return {
    ready: entry.ready,
    byte_count: entry.byte_count,
    sha256: entry.sha256,
  };
}

async function validateObject(response: Response, receipt: Reservation) {
  if (!response.ok || !response.body) {
    await response.body?.cancel();
    throw new UploadFailure(409, "upload_incomplete");
  }
  if (
    response.headers.get("content-type")?.split(";")[0] !== "video/mp4" ||
    Number(response.headers.get("content-length")) !== receipt.byte_count
  ) {
    await response.body.cancel();
    throw new UploadFailure(422, "invalid_video");
  }
  try {
    if (
      await verifyDraftMp4(response.body, receipt.byte_count) !== receipt.sha256
    ) {
      throw new InvalidDraftVideo();
    }
  } catch (error) {
    if (!(error instanceof InvalidDraftVideo)) throw error;
    throw new UploadFailure(422, "invalid_video");
  }
}

function draftVideoStorage(storage: StorageContext, transport: typeof fetch) {
  const root = storage.url + "/storage/v1/object";
  const headers = {
    apikey: storage.serviceKey,
    authorization: "Bearer " + storage.serviceKey,
  };
  const read = (bucket: string) =>
    transport(root + "/authenticated/" + bucket + "/" + storage.id, {
      headers,
      signal: AbortSignal.timeout(30000),
    });
  const copy = () =>
    transport(root + "/copy", {
      method: "POST",
      headers: { ...headers, "content-type": "application/json" },
      body: JSON.stringify({
        bucketId: stagingBucket,
        sourceKey: storage.id,
        destinationBucket: targetBucket,
        destinationKey: storage.id,
      }),
      signal: AbortSignal.timeout(30000),
    });
  const clean = (bucket: typeof stagingBucket | typeof targetBucket) =>
    deleteDraftVideoObjects(storage, bucket, [storage.id], transport);
  return { read, copy, clean };
}

export async function discardDraftVideo(
  storage: StorageContext,
  discard: () => Promise<unknown>,
  transport: typeof fetch,
) {
  const ownsObject = await discard();
  if (typeof ownsObject !== "boolean") {
    throw new UploadFailure(503, "upload_unavailable");
  }
  if (ownsObject) {
    const bucket = draftVideoStorage(storage, transport);
    await Promise.all([
      bucket.clean(stagingBucket),
      bucket.clean(targetBucket),
    ]);
  }
}

export async function finishDraftVideo(
  storage: StorageContext,
  rpc: {
    reservation(): Promise<unknown>;
    finish(): Promise<unknown>;
    canCleanup(): Promise<unknown>;
  },
  transport: typeof fetch,
) {
  const bucket = draftVideoStorage(storage, transport);
  const current = async () => parseReservation(await rpc.reservation());
  const receipt = await current();
  if (receipt.ready) return;

  const staged = await bucket.read(stagingBucket);
  if (!staged.ok) {
    await staged.body?.cancel();
    if ((await current()).ready) return;
    if (staged.status >= 500) {
      throw new UploadFailure(503, "upload_unavailable");
    }
    throw new UploadFailure(409, "upload_incomplete");
  }
  await validateObject(staged, receipt);
  if ((await current()).ready) return;

  const copy = await bucket.copy();
  await copy.body?.cancel();
  // A preceding attempt might have copied the bytes before losing its response.
  // Confirm the destination matches before completing any such retry.
  if (!copy.ok) await validateObject(await bucket.read(targetBucket), receipt);
  try {
    await rpc.finish();
  } catch (error) {
    // Discard or expiration can win after the final copy has begun. Only
    // remove a destination that the database confirms can never be committed.
    const canCleanup = await rpc.canCleanup().catch(() => false);
    if (canCleanup === true) {
      await Promise.all([
        bucket.clean(stagingBucket),
        bucket.clean(targetBucket),
      ]);
    }
    throw error;
  }
  await bucket.clean(stagingBucket);
}
