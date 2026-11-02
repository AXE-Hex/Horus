import { createChatMediaHandler } from "./server.ts";
import { contentDigest } from "./content.ts";
function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw Error(message);
}
const statusPath = Deno.env.get("HORUS_LOCAL_STATUS_FILE");
const credentialsPath = Deno.env.get("HORUS_LOCAL_CREDENTIALS_FILE");
if (!statusPath || !credentialsPath) {
  throw Error("Explicit isolated local test fixtures required");
}
const config = JSON.parse(await Deno.readTextFile(statusPath));
if (config.API_URL !== "http://127.0.0.1:57321") {
  throw Error("Dedicated local backend required");
}
const credentials = JSON.parse(await Deno.readTextFile(credentialsPath));
const handler = createChatMediaHandler({
  url: config.API_URL,
  publicKey: config.ANON_KEY,
  serviceKey: config.SERVICE_ROLE_KEY,
});
async function api(
  path: string,
  token: string,
  body?: unknown,
  method = "POST",
): Promise<unknown> {
  const response = await fetch(config.API_URL + path, {
    method,
    headers: {
      apikey: config.ANON_KEY,
      authorization: `Bearer ${token}`,
      "content-type": "application/json",
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  if (!response.ok) {
    await response.body?.cancel();
    throw Error(`Local API rejected ${response.status}`);
  }
  const text = await response.text();
  return text ? JSON.parse(text) : null;
}
const login = async (role: string) =>
  await api(
    "/auth/v1/token?grant_type=password",
    config.ANON_KEY,
    credentials[role],
  ) as { access_token: string; user: { id: string } };
async function invoke(action: string, id: string, token: string) {
  return await handler(
    new Request("http://local.test/chat-media", {
      method: "POST",
      headers: {
        authorization: `Bearer ${token}`,
        "content-type": "application/json",
      },
      body: JSON.stringify({ action, attachmentId: id }),
    }),
  );
}
Deno.test("real Auth/Storage/Edge workflow validates, sends, downloads and revokes private media", async () => {
  const owner = await login("student"),
    peer = await login("professor"),
    outsider = await login("unrelated");
  const conversation = crypto.randomUUID();
  const ids: string[] = [];
  try {
    await api("/rest/v1/conversations", config.SERVICE_ROLE_KEY, {
      id: conversation,
      created_by: owner.user.id,
      is_group: false,
    });
    await api(
      "/rest/v1/conversation_members",
      config.SERVICE_ROLE_KEY,
      [owner.user.id, peer.user.id].map((user_id) => ({
        conversation_id: conversation,
        user_id,
      })),
    );
    const fixtures = [
      {
        name: "notes.txt",
        mime: "text/plain",
        bytes: new TextEncoder().encode("Synthetic local attachment"),
      },
      {
        name: "report.pdf",
        mime: "application/pdf",
        bytes: new TextEncoder().encode(
          "%PDF-1.7\n1 0 obj<</Type/Catalog>>endobj\n%%EOF",
        ),
      },
      {
        name: "pixel.png",
        mime: "image/png",
        bytes: Uint8Array.from(
          atob(
            "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGPgkLEGAACPAGBjEWITAAAAAElFTkSuQmCC",
          ),
          (c) => c.charCodeAt(0),
        ),
      },
    ];
    for (const fixture of fixtures) {
      const id = crypto.randomUUID();
      ids.push(id);
      const attachment = await api(
        "/rest/v1/rpc/begin_chat_attachment",
        owner.access_token,
        {
          p_id: id,
          p_conversation_id: conversation,
          p_filename: fixture.name,
          p_mime_type: fixture.mime,
          p_byte_count: fixture.bytes.length,
          p_expected_actor: owner.user.id,
        },
      ) as { object_path: string };
      const upload = await fetch(
        `${config.API_URL}/storage/v1/object/chat_uploads/${attachment.object_path}`,
        {
          method: "POST",
          headers: {
            apikey: config.ANON_KEY,
            authorization: `Bearer ${owner.access_token}`,
            "content-type": fixture.mime,
          },
          body: fixture.bytes,
        },
      );
      const uploadCode = upload.status;
      await upload.body?.cancel();
      assert(upload.ok, `Owner quarantine upload failed: ${uploadCode}`);
      const hidden = await fetch(
        `${config.API_URL}/storage/v1/object/authenticated/chat_uploads/${attachment.object_path}`,
        {
          headers: {
            apikey: config.ANON_KEY,
            authorization: `Bearer ${peer.access_token}`,
          },
        },
      );
      await hidden.body?.cancel();
      assert(
        !hidden.ok,
        "Recipient cannot download unverified quarantine bytes",
      );
      const finalized = await invoke("finalize", id, owner.access_token);
      const finalizeCode = finalized.status;
      await finalized.body?.cancel();
      assert(finalized.ok, `Trusted finalization failed ${finalizeCode}`);
    }
    const operation = crypto.randomUUID();
    const send = {
      p_operation_id: operation,
      p_conversation_id: conversation,
      p_content: "Synthetic media verification",
      p_expected_actor: owner.user.id,
      p_attachment_ids: ids,
    };
    const message = await api(
      "/rest/v1/rpc/send_chat_media_message_once",
      owner.access_token,
      send,
    ) as { id: string };
    const retry = await api(
      "/rest/v1/rpc/send_chat_media_message_once",
      owner.access_token,
      send,
    ) as { id: string };
    assert(
      message.id === retry.id,
      "Repeated media send must not duplicate message",
    );
    for (let index = 0; index < ids.length; index++) {
      const read = await invoke("download", ids[index], peer.access_token);
      assert(read.ok, "Authorized peer must download");
      const bytes = new Uint8Array(await read.arrayBuffer());
      assert(
        await contentDigest(bytes) ===
          await contentDigest(fixtures[index].bytes),
        "Downloaded content must match",
      );
      const denied = await invoke(
        "download",
        ids[index],
        outsider.access_token,
      );
      await denied.body?.cancel();
      assert(denied.status === 403, "Unrelated staff must be denied");
    }
    await api(
      `/rest/v1/conversation_members?conversation_id=eq.${conversation}&user_id=eq.${peer.user.id}`,
      config.SERVICE_ROLE_KEY,
      undefined,
      "DELETE",
    );
    const revoked = await invoke("download", ids[0], peer.access_token);
    await revoked.body?.cancel();
    assert(
      revoked.status === 403,
      "Removed member cannot reuse an attachment ID",
    );
    const unauth = await handler(
      new Request("http://local.test/chat-media", {
        method: "POST",
        body: "{}",
      }),
    );
    await unauth.body?.cancel();
    assert(unauth.status === 401, "Anonymous media endpoint denied");
  } finally {
    for (const id of ids) {
      const path = `${conversation}/${owner.user.id}/${id}`;
      for (const bucket of ["chat_uploads", "chat_attachments"]) {
        const response = await fetch(
          `${config.API_URL}/storage/v1/object/${bucket}`,
          {
            method: "DELETE",
            headers: {
              apikey: config.SERVICE_ROLE_KEY,
              authorization: `Bearer ${config.SERVICE_ROLE_KEY}`,
              "content-type": "application/json",
            },
            body: JSON.stringify({ prefixes: [path] }),
          },
        );
        await response.body?.cancel();
      }
    }
    await api(
      `/rest/v1/conversations?id=eq.${conversation}&created_by=eq.${owner.user.id}`,
      config.SERVICE_ROLE_KEY,
      undefined,
      "DELETE",
    );
    // Operation tombstones are private and intentionally retained; this local
    // synthetic conversation is removed without touching unrelated fixtures.
  }
});
