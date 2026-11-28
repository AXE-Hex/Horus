import { deepStrictEqual, equal } from "node:assert/strict";
import { validPdfContainer } from "./pdf_content.ts";
import { createAcademicDraftUploadHandler } from "./server.ts";

const encoder = new TextEncoder();
const decoder = new TextDecoder();
const firstObjects =
  "%PDF-1.7\n1 0 obj\n<</Type /Catalog /Pages 2 0 R>>\nendobj\n" +
  "2 0 obj\n<</Type /Pages /Kids [3 0 R] /Count 1>>\nendobj\n" +
  "3 0 obj\n<</Type /Page /Parent 2 0 R /MediaBox [0 0 100 100]>>\nendobj\n";
const offsets = [1, 2, 3].map((id) =>
  String(firstObjects.indexOf(id + " 0 obj\n")).padStart(10, "0")
);
const classic = firstObjects + "xref\n0 4\n0000000000 65535 f \n" +
  offsets.map((offset) => offset + " 00000 n \n").join("") +
  "trailer\n<</Size 4 /Root 1 0 R>>\nstartxref\n" + firstObjects.length +
  "\n%%EOF\n";
const streamHeader = firstObjects +
  "4 0 obj\n<</Type /XRef /Root 1 0 R /Size 5 /W [1 2 1] /Length 20>>\nstream\n";
const streaming = Uint8Array.from([
  ...encoder.encode(streamHeader),
  0,
  0,
  0,
  255,
  1,
  0,
  Number(offsets[0]),
  0,
  1,
  0,
  Number(offsets[1]),
  0,
  1,
  0,
  Number(offsets[2]),
  0,
  1,
  0,
  firstObjects.length,
  0,
  ...encoder.encode(
    "\nendstream\nendobj\nstartxref\n" + firstObjects.length + "\n%%EOF\n",
  ),
]);

Deno.test("accepts standard PDF cross-reference table and stream containers", () => {
  equal(validPdfContainer(encoder.encode(classic)), true);
  equal(validPdfContainer(streaming), true);
  equal(
    validPdfContainer(encoder.encode(classic.replaceAll("\n", "\r"))),
    true,
  );
});

Deno.test("requires a version, a complete trailer and a cross-reference location", () => {
  for (
    const document of [
      "%PDF-1.7\n%%EOF\n",
      classic.replace("%PDF-1.7", "%PDF-5.1"),
      classic.replace("startxref\n" + firstObjects.length, "startxref\n10"),
      classic.slice(0, -6),
      classic + "unrelated trailing data",
    ]
  ) {
    equal(validPdfContainer(encoder.encode(document)), false);
  }
  const incorrectStream = streaming.slice();
  incorrectStream.set(encoder.encode("Page"), streamHeader.indexOf("XRef"));
  equal(validPdfContainer(incorrectStream), false);
});

const actorConfig = {
  url: "http://127.0.0.1:57321",
  publicKey: "local-client",
  serviceKey: "local-service",
};
const fileId = "12345678-1111-4111-8111-123456781234";

function pdfUpload(contents: string) {
  return new Request(actorConfig.url, {
    method: "POST",
    headers: {
      authorization: "Bearer synthetic-actor",
      "content-type": "application/pdf",
      "x-horus-upload": encodeURIComponent(JSON.stringify({
        courseId: fileId,
        folderId: fileId,
        fileId,
        title: "Lecture handout",
      })),
    },
    body: encoder.encode(contents),
  });
}

Deno.test("a verified PDF uses the authorized bounded draft path", async () => {
  const seen: string[] = [];
  const handler = createAcademicDraftUploadHandler(
    actorConfig,
    async (input, init) => {
      const request = new Request(input, init);
      const route = new URL(request.url).pathname.split("/").at(-1)!;
      seen.push(route);
      if (route === "reserve_academic_draft_upload") {
        const descriptor = await request.json();
        equal(descriptor.p_mime_type, "application/pdf");
        equal(descriptor.p_byte_count, classic.length);
        equal(/^[a-f0-9]{64}$/.test(descriptor.p_sha256), true);
        return Response.json(false);
      }
      if (route === fileId) {
        equal(request.headers.get("content-type"), "application/pdf");
        equal(request.headers.get("x-upsert"), "false");
        equal(decoder.decode(await request.arrayBuffer()), classic);
      }
      return new Response(null, { status: 204 });
    },
  );
  const response = await handler(pdfUpload(classic));
  equal(response.status, 200);
  deepStrictEqual(await response.json(), { id: fileId });
  deepStrictEqual(seen, [
    "authorize_academic_draft_upload",
    "reserve_academic_draft_upload",
    fileId,
    "finish_academic_draft_upload",
  ]);
});

Deno.test("malformed or unauthorized PDFs cannot reach a reservation or Storage", async () => {
  const seen: string[] = [];
  const handler = (permissionStatus: 204 | 403) =>
    createAcademicDraftUploadHandler(actorConfig, (input, init) => {
      const request = new Request(input, init);
      seen.push(new URL(request.url).pathname);
      return Promise.resolve(new Response(null, { status: permissionStatus }));
    });
  const malformed = await handler(204)(pdfUpload("%PDF-1.7\n%%EOF\n"));
  equal(malformed.status, 422);
  deepStrictEqual(await malformed.json(), { code: "invalid_pdf" });
  equal((await handler(403)(pdfUpload(classic))).status, 403);
  deepStrictEqual(
    seen,
    Array(2).fill("/rest/v1/rpc/authorize_academic_draft_upload"),
  );
});
