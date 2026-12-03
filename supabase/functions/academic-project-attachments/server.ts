import { inspectContent, writeContent } from "../academic-draft-upload/server.ts";
import { UploadFailure } from "../academic-draft-upload/upload_failure.ts";
import { canRunVideoCleanup as canRunCleanup } from "../academic-draft-upload/cleanup_authority.ts";

const bucket = "academic-project-attachments";
const uuid = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/;
const deliverableKey = /^[a-zA-Z0-9_-]{1,64}$/;
const headers = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "POST, OPTIONS",
  "access-control-allow-headers": "authorization, apikey, x-client-info, content-type, x-horus-project-file, x-horus-project-cleanup, x-horus-cleanup-token",
  "cache-control": "private, no-store",
  "x-content-type-options": "nosniff",
};
type Config = { url: string; publicKey: string; serviceKey: string; cleanupToken?: string };
type Action =
  | { action: "read" | "discard"; fileId: string }
  | { action: "upload"; fileId: string; teamId: string; deliverable: string; filename: string };

function parseAction(request: Request): Action {
  const raw = request.headers.get("x-horus-project-file") ?? "";
  if (raw.length > 4096) throw new UploadFailure(400, "invalid_upload");
  let data;
  try {
    data = JSON.parse(decodeURIComponent(raw));
  } catch {
    throw new UploadFailure(400, "invalid_upload");
  }
  if (!data || typeof data.fileId !== "string" || !uuid.test(data.fileId)) {
    throw new UploadFailure(400, "invalid_upload");
  }
  const { action, fileId, teamId, deliverable, filename } = data;
  if (action === "read" || action === "discard") return { action, fileId };
  if (action !== "upload" || typeof teamId !== "string" || !uuid.test(teamId) ||
    typeof deliverable !== "string" || !deliverableKey.test(deliverable) ||
    typeof filename !== "string" || filename.trim() !== filename ||
    [...filename].length < 1 || [...filename].length > 120 || /[\p{Cc}/\\]/u.test(filename)) {
    throw new UploadFailure(400, "invalid_upload");
  }
  return { action, fileId, teamId, deliverable, filename };
}

export function createProjectAttachmentsHandler(config: Config, transport = fetch) {
  const storage = `${config.url}/storage/v1/object`;
  const serviceAuthorization = `Bearer ${config.serviceKey}`;
  const serviceHeaders = { apikey: config.serviceKey, authorization: serviceAuthorization };

  async function removeFiles(ids: string[]) {
    const response = await transport(`${storage}/${bucket}`, {
      method: "DELETE",
      headers: { ...serviceHeaders, "content-type": "application/json" },
      body: JSON.stringify({ prefixes: ids }),
      redirect: "error",
      signal: AbortSignal.timeout(20000),
    });
    await response.body?.cancel();
    if (!response.ok) throw new UploadFailure(503, "upload_unavailable");
  }

  return async (request: Request): Promise<Response> => {
    if (request.method === "OPTIONS") return new Response(null, { status: 204, headers });
    try {
      if (request.method !== "POST") throw new UploadFailure(405, "method_not_allowed");
      if (!config.url || !config.publicKey || !config.serviceKey) {
        throw new UploadFailure(503, "upload_unavailable");
      }
      const authorization = request.headers.get("authorization");
      if (!authorization?.startsWith("Bearer ")) throw new UploadFailure(401, "not_authenticated");
      const userHeaders = { apikey: config.publicKey, authorization };

      const rpc = async (name: string, params: Record<string, unknown>, privileged = false) => {
        const response = await transport(`${config.url}/rest/v1/rpc/${name}`, {
          method: "POST",
          headers: { ...(privileged ? serviceHeaders : userHeaders), "content-type": "application/json" },
          body: JSON.stringify(params),
          redirect: "error",
          signal: AbortSignal.timeout(12000),
        });
        if (response.ok) return response.status === 204 ? null : await response.json();
        await response.body?.cancel();
        if (response.status === 401) throw new UploadFailure(401, "not_authenticated");
        if (response.status === 409) throw new UploadFailure(409, "upload_conflict");
        if (response.status === 400) throw new UploadFailure(400, "invalid_project_attachment");
        if (response.status === 403) throw new UploadFailure(403, "attachment_unavailable");
        throw new UploadFailure(503, "upload_unavailable");
      };

      if (request.headers.get("x-horus-project-cleanup") === "discarded") {
        if (!canRunCleanup(request.headers, config)) {
          throw new UploadFailure(403, "attachment_unavailable");
        }
        await request.body?.cancel();
        const ids: unknown = await rpc("claim_discarded_project_attachment_cleanup", {}, true);
        if (!Array.isArray(ids) || ids.length > 50 ||
            ids.some((id) => typeof id !== "string" || !uuid.test(id))) {
          throw new UploadFailure(503, "upload_unavailable");
        }
        if (ids.length) await removeFiles(ids);
        return Response.json({ submitted: ids.length }, { headers });
      }

      const action = parseAction(request);
      if (action.action === "read") {
        const access = await rpc("get_academic_project_attachment", { p_file_id: action.fileId });
        if (!access || access.id !== action.fileId) {
          throw new UploadFailure(404, "attachment_unavailable");
        }
        const object = await transport(`${storage}/authenticated/${bucket}/${action.fileId}`, {
          headers: serviceHeaders, redirect: "error", signal: AbortSignal.timeout(20000),
        });
        if (!object.ok || !object.body) {
          await object.body?.cancel();
          throw new UploadFailure(404, "attachment_unavailable");
        }
        // Use an authenticated response for every read. No reusable permission
        // survives logout, team removal, or the loss of academic scope.
        return new Response(object.body, { headers: {
          ...headers,
          "content-type": "application/octet-stream",
          "content-disposition": "attachment",
        } });
      }

      const identity = await transport(`${config.url}/auth/v1/user`, {
        headers: userHeaders, redirect: "error", signal: AbortSignal.timeout(12000),
      });
      if (!identity.ok) {
        await identity.body?.cancel();
        throw new UploadFailure(401, "not_authenticated");
      }
      const actor = (await identity.json()).id;
      if (typeof actor !== "string" || !uuid.test(actor)) {
        throw new UploadFailure(401, "not_authenticated");
      }
      const file = { p_actor: actor, p_file_id: action.fileId };
      if (action.action === "discard") {
        const removed = await rpc("discard_academic_project_attachment", file, true);
        if (removed !== true) throw new UploadFailure(409, "attachment_unavailable");
        await removeFiles([action.fileId]);
        return Response.json({ id: action.fileId }, { headers });
      }
      if (action.action !== "upload") throw new UploadFailure(400, "invalid_upload");

      const content = await inspectContent(request);
      const teamFile = { ...file, p_team_id: action.teamId };
      const state = await rpc("reserve_academic_project_attachment", {
        ...teamFile, p_deliverable: action.deliverable, p_filename: action.filename,
        p_mime: content.mime, p_byte_count: content.bytes.byteLength, p_sha256: content.sha256,
      }, true);
      if (state !== "ready") {
        if (state !== "reserved") throw new UploadFailure(503, "upload_unavailable");
        await writeContent(config, action.fileId, content, transport, bucket);
        await rpc("finish_academic_project_attachment", teamFile, true);
      }
      return Response.json({
        id: action.fileId, deliverable_id: action.deliverable, filename: action.filename,
        mime: content.mime, byte_count: content.bytes.byteLength, ready: true,
      }, { headers });
    } catch (error) {
      const failure = error instanceof UploadFailure ? error : new UploadFailure(503, "upload_unavailable");
      return Response.json({ code: failure.code }, { status: failure.status, headers });
    }
  };
}
