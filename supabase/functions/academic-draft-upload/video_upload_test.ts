import { deepStrictEqual } from "node:assert/strict";
import { discardDraftVideo, finishDraftVideo } from "./video_upload.ts";

const storage = {
  url: "http://localhost:54321",
  serviceKey: "synthetic-service-key",
  id: "11111111-1111-4111-8111-111111111111",
};
const staging = "/storage/v1/object/academic_video_staging";
const target = "/storage/v1/object/academic_drafts";

for (
  const { scenario, stagingReplies, expectedStagingCalls } of [
    {
      scenario: "successful response",
      stagingReplies: [200],
      expectedStagingCalls: 1,
    },
    {
      scenario: "transient Storage error",
      stagingReplies: [503, 200],
      expectedStagingCalls: 2,
    },
    {
      scenario: "lost response",
      stagingReplies: [new TypeError("Synthetic connection loss"), 200],
      expectedStagingCalls: 2,
    },
    {
      scenario: "persistent Storage outage",
      stagingReplies: [503, 503],
      expectedStagingCalls: 2,
    },
    {
      scenario: "Storage authorization failure",
      stagingReplies: [403],
      expectedStagingCalls: 1,
    },
  ]
) {
  Deno.test(`discard keeps exact cleanup paths on ${scenario}`, async () => {
    const paths: string[] = [];
    const transport: typeof fetch = async (input, init) => {
      const request = new Request(input, init);
      const path = new URL(request.url).pathname;
      deepStrictEqual(request.method, "DELETE");
      deepStrictEqual(request.redirect, "error");
      deepStrictEqual(await request.json(), { prefixes: [storage.id] });
      paths.push(path);
      if (path === target) return new Response("[]", { status: 200 });
      deepStrictEqual(path, staging);
      const reply = stagingReplies.shift();
      if (reply instanceof Error) throw reply;
      if (reply === undefined) throw new Error("Unexpected cleanup attempt");
      return new Response("[]", { status: reply });
    };
    await discardDraftVideo(storage, () => Promise.resolve(true), transport);
    deepStrictEqual(paths.filter((path) => path === target).length, 1);
    deepStrictEqual(
      paths.filter((path) => path === staging).length,
      expectedStagingCalls,
    );
  });
}

Deno.test("no cleanup without discard authority or for a ready video", async () => {
  const transport: typeof fetch = () =>
    Promise.reject(new Error("This operation must not access Storage"));
  await discardDraftVideo(storage, () => Promise.resolve(false), transport);
  await finishDraftVideo(storage, {
    reservation: () =>
      Promise.resolve({
        ready: true,
        byte_count: 1,
        sha256: "a".repeat(64),
      }),
    finish: () =>
      Promise.reject(new Error("A ready video must not finalize again")),
    canCleanup: () => Promise.resolve(false),
  }, transport);
});
