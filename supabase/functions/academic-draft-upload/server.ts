import { validJpeg, validPng, validStaticWebp } from "../_shared/image_content.ts";
import { validPdfContainer } from "./pdf_content.ts";
import { maxTextBytes, validTextContent } from "./text_content.ts";
import { UploadFailure } from "./upload_failure.ts";
import { discardDraftVideo, finishDraftVideo } from "./video_upload.ts";
import { sweepDraftVideos } from "./video_cleanup.ts";
import { canRunVideoCleanup } from "./cleanup_authority.ts";

const maxBytes = 5 * 1024 * 1024;
const uuid = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/;
const cors = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "POST, OPTIONS",
  "access-control-allow-headers":
    "authorization, apikey, x-client-info, content-type, x-horus-upload, x-horus-upload-action",
  "cache-control": "no-store",
};

type Config = {
  url: string;
  publicKey: string;
  serviceKey: string;
  cleanupToken?: string;
};
type Upload = { courseId: string; folderId: string; fileId: string; title: string };
type TextMime = "text/plain" | "text/csv" | "text/markdown";
type Mime = "image/png" | "image/jpeg" | "image/webp" | "application/pdf" | TextMime;

function isTextMime(value: string | null): value is TextMime {
  return value === "text/plain" || value === "text/csv" || value === "text/markdown";
}
type VerifiedContent = { mime: Mime; bytes: Uint8Array<ArrayBuffer>; sha256: string };

function readUpload(request: Request): Upload {
  const encoded = request.headers.get("x-horus-upload") ?? "";
  if (encoded.length > 8192) throw new UploadFailure(400, "invalid_upload");
  let payload: Partial<Upload> | null;
  try {
    payload = JSON.parse(decodeURIComponent(encoded));
  } catch (error) {
    if (!(error instanceof SyntaxError || error instanceof URIError)) throw error;
    throw new UploadFailure(400, "invalid_upload");
  }
  if (!payload || typeof payload !== "object") throw new UploadFailure(400, "invalid_upload");
  const { courseId, folderId, fileId, title } = payload;
  const isId = (id: unknown): id is string => typeof id === "string" && uuid.test(id);
  if (!isId(courseId) || !isId(folderId) || !isId(fileId)) {
    throw new UploadFailure(400, "invalid_upload");
  }
  if (typeof title !== "string" || title.trim() !== title ||
      [...title].length < 1 || [...title].length > 120 || /\p{Cc}/u.test(title)) {
    throw new UploadFailure(400, "invalid_title");
  }
  return { courseId, folderId, fileId, title };
}

async function readBounded(body: ReadableStream<Uint8Array> | null, limit = maxBytes) {
  if (!body) throw new UploadFailure(400, "empty_upload");
  const reader = body.getReader();
  const buffer = new Uint8Array(limit);
  let length = 0;
  try {
    while (true) {
      const chunk = await reader.read();
      if (chunk.done) return buffer.subarray(0, length);
      if (chunk.value.byteLength > limit - length) {
        await reader.cancel();
        throw new UploadFailure(413, "upload_too_large");
      }
      buffer.set(chunk.value, length);
      length += chunk.value.byteLength;
    }
  } finally {
    reader.releaseLock();
  }
}

async function digest(bytes: Uint8Array<ArrayBuffer>) {
  const hash = new Uint8Array(await crypto.subtle.digest("SHA-256", bytes));
  return Array.from(hash, (byte) => byte.toString(16).padStart(2, "0")).join("");
}

export async function inspectContent(request: Request): Promise<VerifiedContent> {
  const mime = request.headers.get("content-type");
  const text = isTextMime(mime);
  if (
    !text && mime !== "image/png" && mime !== "image/jpeg" &&
    mime !== "image/webp" && mime !== "application/pdf"
  ) {
    throw new UploadFailure(415, "image_format_unsupported");
  }
  const limit = text ? maxTextBytes : maxBytes;
  if (Number(request.headers.get("content-length")) > limit) {
    throw new UploadFailure(413, "upload_too_large");
  }
  const bytes = await readBounded(request.body, limit);
  const valid = text
    ? validTextContent(bytes)
    : mime === "application/pdf"
    ? validPdfContainer(bytes)
    : mime === "image/png"
    ? validPng(bytes)
    : mime === "image/webp"
    ? validStaticWebp(bytes)
    : validJpeg(bytes);
  if (!valid) {
    throw new UploadFailure(
      422, text ? "invalid_text" : mime === "application/pdf" ? "invalid_pdf" : "invalid_image",
    );
  }
  return { mime, bytes, sha256: await digest(bytes) };
}

function requireRpcSuccess(response: Response) {
  switch (response.status) {
    case 401: throw new UploadFailure(401, "not_authenticated");
    case 403: throw new UploadFailure(403, "draft_unavailable");
    case 409: throw new UploadFailure(409, "upload_conflict");
    case 429: throw new UploadFailure(429, "upload_limit");
  }
  if (!response.ok) throw new UploadFailure(503, "upload_unavailable");
}

function makeRpcClient(
  config: Config,
  authorization: string,
  requestFetch: typeof fetch,
  apiKey = config.publicKey,
) {
  return async (name: string, params: Record<string, string | number>) => {
    const response = await requestFetch(`${config.url}/rest/v1/rpc/${name}`, {
      method: "POST",
      headers: { apikey: apiKey, authorization, "content-type": "application/json" },
      body: JSON.stringify(params),
      redirect: "error",
      signal: AbortSignal.timeout(12000),
    });
    requireRpcSuccess(response);
    return response;
  };
}

export async function writeContent(
  config: Config,
  id: string,
  content: VerifiedContent,
  requestFetch: typeof fetch,
  bucket = "academic_drafts",
) {
  const headers = { apikey: config.serviceKey, authorization: `Bearer ${config.serviceKey}` };
  const path = `${config.url}/storage/v1/object`;
  const object = `${bucket}/${id}`;
  const upload = await requestFetch(`${path}/${object}`, {
    method: "POST",
    headers: {
      ...headers, "content-type": content.mime, "x-upsert": "false", "cache-control": "no-store",
    },
    body: content.bytes,
    redirect: "error",
    signal: AbortSignal.timeout(20000),
  });
  await upload.body?.cancel();
  if (upload.ok) return;

  // A retry or concurrent request may have created the same immutable object.
  const existing = await requestFetch(`${path}/authenticated/${object}`, {
    headers, redirect: "error", signal: AbortSignal.timeout(12000),
  });
  if (!existing.ok) {
    await existing.body?.cancel();
    throw new UploadFailure(503, "upload_unavailable");
  }
  if (await digest(await readBounded(existing.body)) !== content.sha256) {
    throw new UploadFailure(409, "upload_conflict");
  }
}

export function createAcademicDraftUploadHandler(config: Config, requestFetch = fetch) {
  return async (request: Request): Promise<Response> => {
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers: cors });
    try {
      if (request.method !== "POST") throw new UploadFailure(405, "method_not_allowed");
      if (!config.url || !config.publicKey || !config.serviceKey) {
        throw new UploadFailure(503, "upload_unavailable");
      }
      const authorization = request.headers.get("authorization") ?? "";
      if (!authorization.startsWith("Bearer ")) throw new UploadFailure(401, "not_authenticated");
      const action = request.headers.get("x-horus-upload-action");
      if (action === "cleanup-video") {
        if (!canRunVideoCleanup(request.headers, config)) {
          throw new UploadFailure(403, "draft_unavailable");
        }
        await request.body?.cancel();
        const serviceRpc = makeRpcClient(
          config, `Bearer ${config.serviceKey}`, requestFetch, config.serviceKey,
        );
        const candidates = await serviceRpc("next_academic_draft_video_cleanup", {});
        const summary = await sweepDraftVideos(
          config, await candidates.json(), requestFetch,
        );
        return Response.json(summary, {
          headers: cors,
          status: summary.acknowledged === summary.submitted ? 200 : 503,
        });
      }
      const upload = readUpload(request);
      const rpc = makeRpcClient(config, authorization, requestFetch);
      const folder = { p_course_id: upload.courseId, p_folder_id: upload.folderId };
      const file = { ...folder, p_file_id: upload.fileId };
      if (action === "discard-video") {
        await request.body?.cancel();
        await discardDraftVideo(
          { url: config.url, serviceKey: config.serviceKey, id: upload.fileId },
          async () => (await rpc("discard_academic_draft_video_upload", file)).json(),
          requestFetch,
        );
        return Response.json({ id: upload.fileId }, { headers: cors });
      }
      if (action === "finish-video") {
        await request.body?.cancel();
        await finishDraftVideo(
          { url: config.url, serviceKey: config.serviceKey, id: upload.fileId },
          {
            reservation: async () => (await rpc("get_academic_draft_video_upload", file)).json(),
            finish: () => rpc("finish_academic_draft_upload", file),
            canCleanup: async () => {
              const authorized = makeRpcClient(config, `Bearer ${config.serviceKey}`, requestFetch, config.serviceKey);
              return (await authorized("can_cleanup_academic_draft_video", file)).json();
            },
          },
          requestFetch,
        );
        return Response.json({ id: upload.fileId }, { headers: cors });
      }
      await rpc("authorize_academic_draft_upload", folder);
      const content = await inspectContent(request);
      const reservation = await rpc("reserve_academic_draft_upload", {
        ...file, p_title: upload.title, p_mime_type: content.mime,
        p_byte_count: content.bytes.byteLength, p_sha256: content.sha256,
      });
      const ready: unknown = await reservation.json();
      if (typeof ready !== "boolean") throw new UploadFailure(503, "upload_unavailable");
      if (!ready) {
        await writeContent(config, upload.fileId, content, requestFetch);
        await rpc("finish_academic_draft_upload", file);
      }
      return Response.json({ id: upload.fileId }, { headers: cors });
    } catch (error) {
      const failure = error instanceof UploadFailure ? error : new UploadFailure(503, "upload_unavailable");
      return Response.json({ code: failure.code }, { status: failure.status, headers: cors });
    }
  };
}
