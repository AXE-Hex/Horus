import { deepStrictEqual, equal } from "node:assert/strict";
import { createAcademicDraftUploadHandler } from "./server.ts";
import { maxTextBytes, validTextContent } from "./text_content.ts";

const encoder = new TextEncoder();
const config = {
  url: "http://127.0.0.1:57321",
  publicKey: "test",
  serviceKey: "test",
};
const id = "12345678-1111-4111-8111-123456781234";

Deno.test("recognizes bounded Unicode text independently of media label", () => {
  equal(
    validTextContent(encoder.encode("\uFEFFSample\t資料\r\nالعربية")),
    true,
  );
  equal(validTextContent(encoder.encode("a".repeat(maxTextBytes))), true);
  for (
    const invalid of [
      new Uint8Array(),
      new Uint8Array([0xC3, 0x28]),
      encoder.encode("only\u0000zero"),
      encoder.encode("control\u009B"),
      encoder.encode("\uFEFF"),
      encoder.encode("a".repeat(maxTextBytes + 1)),
    ]
  ) equal(validTextContent(invalid), false);
});

function upload(mime: string, bytes: Uint8Array<ArrayBuffer>) {
  return new Request(config.url, {
    method: "POST",
    headers: {
      authorization: "Bearer synthetic-actor",
      "content-type": mime,
      "x-horus-upload": encodeURIComponent(JSON.stringify({
        courseId: id,
        folderId: id,
        fileId: id,
        title: "Synthetic document",
      })),
    },
    body: bytes,
  });
}

Deno.test("text formats retain verified MIME and bytes through authorized private Storage", async () => {
  const examples = {
    "text/plain": "ملف نصي\nUse the existing draft tools.",
    "text/csv": 'Topic,Value\r\n"One, Two",3\r\n',
    "text/markdown": "# A heading\n[Example](example)\n",
  };
  for (const [mime, content] of Object.entries(examples)) {
    const bytes = encoder.encode(content);
    const calls: string[] = [];
    const handler = createAcademicDraftUploadHandler(
      config,
      async (input, init) => {
        const request = new Request(input, init);
        const route = new URL(request.url).pathname.split("/").at(-1)!;
        calls.push(route);
        if (route === "reserve_academic_draft_upload") {
          const descriptor = await request.json();
          equal(descriptor.p_mime_type, mime);
          equal(descriptor.p_byte_count, bytes.length);
          return Response.json(false);
        }
        if (route === id) {
          equal(request.headers.get("content-type"), mime);
          equal(request.headers.get("x-upsert"), "false");
          deepStrictEqual(new Uint8Array(await request.arrayBuffer()), bytes);
        }
        return new Response(null, { status: 204 });
      },
    );
    equal((await handler(upload(mime, bytes))).status, 200);
    deepStrictEqual(calls, [
      "authorize_academic_draft_upload",
      "reserve_academic_draft_upload",
      id,
      "finish_academic_draft_upload",
    ]);
  }
});

Deno.test("out-of-scope and invalid text never reach draft reservation or Storage", async () => {
  for (
    const [authorization, payload, status] of [
      [403, encoder.encode("Permitted UTF-8"), 403],
      [204, new Uint8Array([0xff]), 422],
      [204, new Uint8Array(maxTextBytes + 1), 413],
    ] as const
  ) {
    const calls: string[] = [];
    const handler = createAcademicDraftUploadHandler(config, (input, init) => {
      calls.push(
        new URL(new Request(input, init).url).pathname.split("/").at(-1)!,
      );
      return Promise.resolve(new Response(null, { status: authorization }));
    });
    equal((await handler(upload("text/plain", payload))).status, status);
    deepStrictEqual(calls, ["authorize_academic_draft_upload"]);
  }
});
