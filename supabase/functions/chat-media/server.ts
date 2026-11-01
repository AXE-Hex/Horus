import { contentDigest, inspectContent } from "./content.ts";

type Configuration = { url: string; publicKey: string; serviceKey: string };
type Attachment = {
  id: string;
  object_path: string;
  state: string;
  byte_count: number;
  mime_type: string;
  filename: string;
};
const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const cors = {
  "access-control-allow-origin": "*",
  "access-control-allow-headers":
    "authorization, x-client-info, apikey, content-type",
  "access-control-allow-methods": "POST, GET, OPTIONS",
  "access-control-expose-headers":
    "content-length, content-range, accept-ranges",
  "cache-control": "no-store",
  "x-content-type-options": "nosniff",
};
const json = (status: number, payload: unknown) =>
  new Response(JSON.stringify(payload), {
    status,
    headers: { ...cors, "content-type": "application/json" },
  });

export function createChatMediaHandler(
  config: Configuration,
  transport: typeof fetch = fetch,
) {
  const base = config.url.replace(/\/$/, "");
  const serverHeaders = {
    apikey: config.serviceKey,
    authorization: `Bearer ${config.serviceKey}`,
  };
  async function rpc(
    name: string,
    body: Record<string, unknown>,
    bearer: string,
    service = false,
  ): Promise<unknown> {
    const response = await transport(`${base}/rest/v1/rpc/${name}`, {
      method: "POST",
      signal: AbortSignal.timeout(10000),
      headers: {
        ...(service
          ? serverHeaders
          : { apikey: config.publicKey, authorization: bearer }),
        "content-type": "application/json",
      },
      body: JSON.stringify(body),
    });
    if (!response.ok) {
      throw Error(
        response.status === 401 || response.status === 403
          ? "denied"
          : "unavailable",
      );
    }
    const payload = await response.text();
    return payload ? JSON.parse(payload) : null;
  }
  const objectUrl = (bucket: string, path: string) =>
    `${base}/storage/v1/object/${bucket}/${
      path.split("/").map(encodeURIComponent).join("/")
    }`;
  async function remove(bucket: string, path: string) {
    const response = await transport(`${base}/storage/v1/object/${bucket}`, {
      method: "DELETE",
      headers: { ...serverHeaders, "content-type": "application/json" },
      body: JSON.stringify({ prefixes: [path] }),
      signal: AbortSignal.timeout(10000),
    });
    if (!response.ok && response.status !== 404) {
      throw Error("cleanup_unavailable");
    }
  }
  return async (request: Request): Promise<Response> => {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: cors });
    }
    if (!["POST", "GET"].includes(request.method)) {
      return json(405, { error: "method_not_allowed" });
    }
    const bearer = request.headers.get("authorization") ?? "";
    if (!bearer.startsWith("Bearer ") || bearer.length > 10000) {
      return json(401, { error: "unauthorized" });
    }
    try {
      if (Number(request.headers.get("content-length") ?? "0") > 4096) {
        return json(413, { error: "request_too_large" });
      }
      let raw = "";
      if (request.method === "POST") {
        const reader = request.body?.getReader();
        const decoder = new TextDecoder("utf-8", { fatal: true });
        let count = 0;
        if (reader) {
          try {
            while (true) {
              const chunk = await reader.read();
              if (chunk.done) break;
              count += chunk.value.length;
              if (count > 4096) {
                await reader.cancel();
                return json(413, { error: "request_too_large" });
              }
              raw += decoder.decode(chunk.value, { stream: true });
            }
            raw += decoder.decode();
          } finally {
            reader.releaseLock();
          }
        }
      }
      let body: { action?: string; attachmentId?: string };
      try {
        body = request.method === "GET"
          ? {
            action: "download",
            attachmentId:
              new URL(request.url).searchParams.get("attachmentId") ?? "",
          }
          : JSON.parse(raw);
        if (!body || typeof body !== "object" || Array.isArray(body)) {
          throw Error("invalid_request");
        }
      } catch {
        return json(400, { error: "invalid_request" });
      }
      if (body.action === "cleanup") {
        if (bearer !== `Bearer ${config.serviceKey}`) {
          return json(403, { error: "denied" });
        }
        const candidates = await rpc(
          "chat_attachment_cleanup_candidates",
          { p_limit: 100 },
          bearer,
          true,
        ) as Attachment[];
        for (const attachment of candidates) {
          await remove("chat_uploads", attachment.object_path);
          await remove("chat_attachments", attachment.object_path);
          await rpc(
            "expire_chat_attachment",
            { p_id: attachment.id },
            bearer,
            true,
          );
        }
        return json(200, { cleaned: candidates.length });
      }
      if (
        !body.attachmentId || !uuid.test(body.attachmentId) ||
        !["finalize", "download", "cancel"].includes(body.action ?? "")
      ) {
        return json(400, { error: "invalid_request" });
      }
      // GoTrue validates the user's actual token; service access never substitutes
      // for the caller's session/membership authorization in the protected RPC.
      const identity = await transport(`${base}/auth/v1/user`, {
        headers: { apikey: config.publicKey, authorization: bearer },
        signal: AbortSignal.timeout(10000),
      });
      if (!identity.ok) return json(401, { error: "unauthorized" });
      if (body.action === "cancel") {
        const attachment = await rpc("chat_attachment_access", {
          p_id: body.attachmentId,
          p_upload: true,
        }, bearer) as Attachment;
        await rpc(
          "cancel_chat_attachment",
          { p_id: body.attachmentId },
          bearer,
        );
        await remove("chat_uploads", attachment.object_path);
        await remove("chat_attachments", attachment.object_path);
        return json(200, { cancelled: true });
      }
      const attachment = await rpc("chat_attachment_access", {
        p_id: body.attachmentId,
        p_upload: body.action === "finalize",
      }, bearer) as Attachment;
      if (body.action === "download") {
        const range = request.headers.get("range");
        if (range && !/^bytes=\d*-\d*$/.test(range)) {
          return json(416, { error: "invalid_range" });
        }
        const response = await transport(
          objectUrl("chat_attachments", attachment.object_path),
          {
            headers: { ...serverHeaders, ...(range ? { range } : {}) },
            signal: AbortSignal.timeout(20000),
          },
        );
        if (!response.ok) {
          return json(response.status === 416 ? 416 : 503, {
            error: "media_unavailable",
          });
        }
        const headers = new Headers({
          ...cors,
          "content-type": request.method === "POST"
            ? "application/octet-stream"
            : attachment.mime_type,
          "content-security-policy": "default-src 'none'; sandbox",
          "accept-ranges": "bytes",
          "content-disposition": `attachment; filename*=UTF-8''${
            encodeURIComponent(attachment.filename)
          }`,
        });
        for (const name of ["content-length", "content-range"]) {
          const value = response.headers.get(name);
          if (value) headers.set(name, value);
        }
        return new Response(response.body, {
          status: response.status,
          headers,
        });
      }
      if (attachment.state === "ready") {
        return json(200, { id: attachment.id, state: "ready" });
      }
      const response = await transport(
        objectUrl("chat_uploads", attachment.object_path),
        { headers: serverHeaders, signal: AbortSignal.timeout(20000) },
      );
      if (!response.ok) return json(409, { error: "upload_incomplete" });
      if (
        Number(response.headers.get("content-length") ?? "0") > 25 * 1024 * 1024
      ) return json(413, { error: "invalid_content" });
      const bytes = new Uint8Array(await response.arrayBuffer());
      if (bytes.length !== attachment.byte_count) {
        return json(400, { error: "invalid_content" });
      }
      const { durationMs } = inspectContent(bytes, attachment.mime_type);
      const digest = await contentDigest(bytes);
      const uploaded = await transport(
        objectUrl("chat_attachments", attachment.object_path),
        {
          method: "POST",
          headers: {
            ...serverHeaders,
            "content-type": attachment.mime_type,
            "x-upsert": "false",
          },
          body: bytes,
          signal: AbortSignal.timeout(30000),
        },
      );
      if (!uploaded.ok) {
        if (uploaded.status !== 409 && uploaded.status !== 400) {
          return json(503, { error: "media_unavailable" });
        }
        const prior = await transport(
          objectUrl("chat_attachments", attachment.object_path),
          { headers: serverHeaders, signal: AbortSignal.timeout(20000) },
        );
        if (
          !prior.ok ||
          await contentDigest(new Uint8Array(await prior.arrayBuffer())) !==
            digest
        ) return json(409, { error: "verification_conflict" });
      }
      await rpc(
        "verify_chat_attachment",
        {
          p_id: attachment.id,
          p_sha256: digest,
          p_byte_count: bytes.length,
          p_mime_type: attachment.mime_type,
          p_duration_ms: durationMs ?? null,
        },
        bearer,
        true,
      );
      await remove("chat_uploads", attachment.object_path);
      return json(200, { id: attachment.id, state: "ready" });
    } catch (error) {
      const code = error instanceof Error ? error.message : "unavailable";
      return json(
        code === "denied" ? 403 : code === "invalid_content" ? 400 : 503,
        {
          error: ["denied", "invalid_content"].includes(code)
            ? code
            : "media_unavailable",
        },
      );
    }
  };
}
