import { deepStrictEqual, equal } from "node:assert/strict";
import { createProjectAttachmentsHandler } from "./server.ts";

const config = {
  url: "http://127.0.0.1:57321",
  publicKey: "synthetic-public-token",
  serviceKey: "synthetic-service-token",
  cleanupToken: "a".repeat(64),
};
const discardedId = "11111111-1111-4111-8111-111111111111";

function cleanupRequest(bearer: string, token = "") {
  return new Request(config.url, {
    method: "POST",
    headers: {
      authorization: `Bearer ${bearer}`,
      "x-horus-project-cleanup": "discarded",
      "x-horus-cleanup-token": token,
    },
  });
}

Deno.test("attachment cleanup rejects every unprivileged caller before touching Storage", async () => {
  const handler = createProjectAttachmentsHandler(config, () => {
    throw new Error("Rejected callers must not reach the database or Storage");
  });
  for (
    const request of [
      cleanupRequest("synthetic-student-token", config.cleanupToken),
      cleanupRequest(config.publicKey, "b".repeat(64)),
    ]
  ) {
    equal((await handler(request)).status, 403);
  }
});

Deno.test("authorized cleanup removes only the exact discarded objects returned by the bounded claim", async () => {
  const calls: string[] = [];
  const handler = createProjectAttachmentsHandler(config, async (url, init) => {
    const request = new Request(url, init);
    const path = new URL(request.url).pathname;
    calls.push(path);
    equal(request.headers.get("authorization"), `Bearer ${config.serviceKey}`);
    if (calls.length === 1) {
      equal(request.method, "POST");
      deepStrictEqual(await request.json(), {});
      return Response.json([discardedId]);
    }
    equal(request.method, "DELETE");
    deepStrictEqual(await request.json(), { prefixes: [discardedId] });
    return Response.json([]);
  });
  const response = await handler(
    cleanupRequest(config.publicKey, config.cleanupToken),
  );
  equal(response.status, 200);
  deepStrictEqual(await response.json(), { submitted: 1 });
  deepStrictEqual(calls, [
    "/rest/v1/rpc/claim_discarded_project_attachment_cleanup",
    "/storage/v1/object/academic-project-attachments",
  ]);
});

Deno.test("cleanup reports Storage failure and refuses invalid database keys", async () => {
  let deletions = 0;
  let candidates: string[] = [discardedId];
  const handler = createProjectAttachmentsHandler(
    config,
    (_url, init) => {
      if (init?.method === "POST") {
        return Promise.resolve(Response.json(candidates));
      }
      deletions++;
      return Promise.resolve(new Response(null, { status: 503 }));
    },
  );
  equal((await handler(cleanupRequest(config.serviceKey))).status, 503);
  equal(deletions, 1);
  candidates = ["invalid-object-key"];
  equal((await handler(cleanupRequest(config.serviceKey))).status, 503);
  equal(deletions, 1);
});
