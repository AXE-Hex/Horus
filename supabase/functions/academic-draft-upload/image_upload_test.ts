import { deepStrictEqual, equal } from "node:assert/strict";
import { createAcademicDraftUploadHandler } from "./server.ts";

const config = {
  url: "http://127.0.0.1:57321",
  publicKey: "local-client",
  serviceKey: "local-service",
};
const id = "11111111-1111-4111-8111-111111111111";
const png = Uint8Array.from(
  atob(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGPgkLEGAACPAGBjEWITAAAAAElFTkSuQmCC",
  ),
  (octet) => octet.charCodeAt(0),
);

Deno.test("draft image writes and duplicate verification refuse redirects", async () => {
  const storageCalls: string[] = [];
  const handler = createAcademicDraftUploadHandler(config, (input, init) => {
    const request = new Request(input, init);
    const path = new URL(request.url).pathname;
    if (path.startsWith("/rest/v1/rpc/")) {
      return Promise.resolve(
        path.endsWith("reserve_academic_draft_upload")
          ? Response.json(false)
          : new Response(null, { status: 204 }),
      );
    }
    storageCalls.push(request.method);
    equal(request.redirect, "error");
    equal(new URL(request.url).origin, config.url);
    equal(request.headers.get("authorization"), "Bearer local-service");
    return Promise.resolve(
      request.method === "POST"
        ? new Response(null, { status: 409 })
        : new Response(png),
    );
  });
  const response = await handler(
    new Request(new URL("/functions/v1/academic-draft-upload", config.url), {
      method: "POST",
      headers: {
        authorization: "Bearer local-user",
        "content-type": "image/png",
        "x-horus-upload": encodeURIComponent(JSON.stringify({
          courseId: id,
          folderId: id,
          fileId: id,
          title: "Example",
        })),
      },
      body: png,
    }),
  );
  equal(response.status, 200);
  deepStrictEqual(storageCalls, ["POST", "GET"]);
  deepStrictEqual(await response.json(), { id });
});
