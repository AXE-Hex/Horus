import { deepStrictEqual, equal } from "node:assert/strict";
import { createAcademicDraftUploadHandler } from "./server.ts";
import { stagingBucket, targetBucket } from "./video_cleanup.ts";

const config = {
  url: "http://127.0.0.1:57321",
  publicKey: "synthetic-publishable-token",
  serviceKey: "synthetic-worker-token",
};
const stagingId = "11111111-1111-4111-8111-111111111111";
const finalId = "22222222-2222-4222-8222-222222222222";

function cleanupRequest(token: string) {
  return new Request(`${config.url}/functions/v1/academic-draft-upload`, {
    method: "POST",
    headers: {
      authorization: `Bearer ${token}`,
      "x-horus-upload-action": "cleanup-video",
    },
  });
}

Deno.test("the dedicated scheduler credential grants only the configured bounded sweep", async () => {
  const cleanupToken = "a".repeat(64);
  const calls: string[] = [];
  const handler = createAcademicDraftUploadHandler({
    ...config,
    cleanupToken,
  }, (input, init) => {
    const request = new Request(input, init);
    calls.push(new URL(request.url).pathname);
    equal(request.headers.get("authorization"), `Bearer ${config.serviceKey}`);
    equal(request.headers.get("x-horus-cleanup-token"), null);
    return Promise.resolve(Response.json([]));
  });
  for (
    const [bearer, supplied] of [
      [config.publicKey, ""],
      [config.publicKey, "b".repeat(64)],
      ["synthetic-user-token", cleanupToken],
    ]
  ) {
    const request = cleanupRequest(bearer);
    request.headers.set("x-horus-cleanup-token", supplied);
    equal((await handler(request)).status, 403);
  }
  deepStrictEqual(calls, []);
  const request = cleanupRequest(config.publicKey);
  request.headers.set("x-horus-cleanup-token", cleanupToken);
  const reply = await handler(request);
  equal(reply.status, 200);
  deepStrictEqual(await reply.json(), { submitted: 0, acknowledged: 0 });
  deepStrictEqual(calls, ["/rest/v1/rpc/next_academic_draft_video_cleanup"]);

  const unrelated = cleanupRequest(config.publicKey);
  unrelated.headers.set("x-horus-cleanup-token", cleanupToken);
  unrelated.headers.set("x-horus-upload-action", "finish-video");
  equal((await handler(unrelated)).status, 400);
  equal(calls.length, 1);
});

Deno.test("cleanup worker rejects a client token before dispatching any request", async () => {
  const handler = createAcademicDraftUploadHandler(
    config,
    () =>
      Promise.reject(new Error("Unauthorized cleanup must not reach Storage")),
  );
  equal((await handler(cleanupRequest(config.publicKey))).status, 403);
});

Deno.test("cleanup batches the exact valid candidates returned by the service RPC", async () => {
  const deletions: Record<string, unknown> = {};
  const handler = createAcademicDraftUploadHandler(
    config,
    async (input, init) => {
      const request = new Request(input, init);
      const path = new URL(request.url).pathname;
      equal(
        request.headers.get("authorization"),
        `Bearer ${config.serviceKey}`,
      );
      equal(request.redirect, "error");
      if (path === "/rest/v1/rpc/next_academic_draft_video_cleanup") {
        deepStrictEqual(await request.json(), {});
        return Response.json([
          { bucket_id: stagingBucket, file_id: stagingId },
          { bucket_id: stagingBucket, file_id: stagingId },
          { bucket_id: targetBucket, file_id: finalId },
        ]);
      }
      equal(request.method, "DELETE");
      deletions[path] = await request.json();
      return Response.json([]);
    },
  );
  const response = await handler(cleanupRequest(config.serviceKey));
  equal(response.status, 200);
  deepStrictEqual(await response.json(), { submitted: 2, acknowledged: 2 });
  deepStrictEqual(deletions, {
    [`/storage/v1/object/${stagingBucket}`]: { prefixes: [stagingId] },
    [`/storage/v1/object/${targetBucket}`]: { prefixes: [finalId] },
  });
});

Deno.test("a transient outage does not prevent the other bucket from being processed", async () => {
  let stagingAttempts = 0;
  const handler = createAcademicDraftUploadHandler(config, (input, init) => {
    const path = new URL(new Request(input, init).url).pathname;
    if (path === "/rest/v1/rpc/next_academic_draft_video_cleanup") {
      return Promise.resolve(Response.json([
        { bucket_id: stagingBucket, file_id: stagingId },
        { bucket_id: targetBucket, file_id: finalId },
      ]));
    }
    if (path === `/storage/v1/object/${stagingBucket}`) {
      stagingAttempts++;
      return Promise.resolve(new Response(null, { status: 503 }));
    }
    equal(path, `/storage/v1/object/${targetBucket}`);
    return Promise.resolve(Response.json([]));
  });
  const response = await handler(cleanupRequest(config.serviceKey));
  equal(response.status, 503);
  deepStrictEqual(await response.json(), { submitted: 2, acknowledged: 1 });
  equal(stagingAttempts, 2);
});

Deno.test("a malformed candidate page fails closed before any Storage request", async () => {
  let deletions = 0;
  const handler = createAcademicDraftUploadHandler(config, (input, init) => {
    const request = new Request(input, init);
    if (request.method === "DELETE") deletions++;
    return Promise.resolve(Response.json([
      { bucket_id: stagingBucket, file_id: stagingId },
      { bucket_id: "course_files", file_id: finalId },
    ]));
  });
  equal((await handler(cleanupRequest(config.serviceKey))).status, 503);
  equal(deletions, 0);
});
