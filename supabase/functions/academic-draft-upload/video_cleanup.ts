import { UploadFailure } from "./upload_failure.ts";

export const stagingBucket = "academic_video_staging";
export const targetBucket = "academic_drafts";
type VideoBucket = typeof stagingBucket | typeof targetBucket;
type StorageAccess = { url: string; serviceKey: string };
const maxObjectsPerBucket = 50;
const maxImmediateCleanupAttempts = 2;
const objectId = /^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$/;

export async function deleteDraftVideoObjects(
  access: StorageAccess,
  bucket: VideoBucket,
  ids: readonly string[],
  transport: typeof fetch,
): Promise<boolean> {
  if (ids.length === 0) return true;
  const signal = AbortSignal.timeout(10000);
  for (let attempt = 0; attempt < maxImmediateCleanupAttempts; attempt++) {
    if (signal.aborted) break;
    try {
      const response = await transport(
        `${access.url}/storage/v1/object/${bucket}`,
        {
          method: "DELETE",
          headers: {
            apikey: access.serviceKey,
            authorization: `Bearer ${access.serviceKey}`,
            "content-type": "application/json",
          },
          body: JSON.stringify({ prefixes: ids }),
          redirect: "error",
          signal,
        },
      );
      await response.body?.cancel();
      if (response.status < 500) return response.ok;
    } catch (error) {
      if (!(error instanceof DOMException || error instanceof TypeError)) {
        throw error;
      }
    }
    // This idempotent retry uses the same keys within the same deadline.
  }
  return false;
}

function groupCandidates(payload: unknown): Map<VideoBucket, Set<string>> {
  const grouped = new Map<VideoBucket, Set<string>>([
    [stagingBucket, new Set()],
    [targetBucket, new Set()],
  ]);
  if (!Array.isArray(payload) || payload.length > maxObjectsPerBucket * 2) {
    throw new UploadFailure(503, "upload_unavailable");
  }
  for (const entry of payload) {
    const bucket = entry?.bucket_id;
    const id = entry?.file_id;
    const keys = grouped.get(bucket);
    if (!keys || typeof id !== "string" || !objectId.test(id)) {
      throw new UploadFailure(503, "upload_unavailable");
    }
    keys.add(id);
    if (keys.size > maxObjectsPerBucket) {
      throw new UploadFailure(503, "upload_unavailable");
    }
  }
  return grouped;
}

export async function sweepDraftVideos(
  access: StorageAccess,
  payload: unknown,
  transport: typeof fetch,
) {
  const candidates = groupCandidates(payload);
  const results = await Promise.all(
    Array.from(candidates, async ([bucket, keys]) => {
      const acknowledged = await deleteDraftVideoObjects(
        access,
        bucket,
        [...keys],
        transport,
      );
      return {
        submitted: keys.size,
        acknowledged: acknowledged ? keys.size : 0,
      };
    }),
  );
  return {
    submitted: results.reduce((count, result) => count + result.submitted, 0),
    acknowledged: results.reduce(
      (count, result) => count + result.acknowledged,
      0,
    ),
  };
}
