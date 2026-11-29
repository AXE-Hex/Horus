import { equal } from "node:assert/strict";
import { validStaticWebp } from "../_shared/image_content.ts";

const decode = (encoded: string): Uint8Array =>
  Uint8Array.from(atob(encoded), (character) => character.charCodeAt(0));

const lossy = decode(
  "UklGRloAAABXRUJQVlA4IE4AAACQAwCdASoUAAwAPpE6mEeloyKhMAgAsBIJaACdMoMYAEmNVNWgAP72sj4bND70OENav+WbK79SaU11X1OJghXOJtrORi52job0fAPVAAA=",
);
const lossless = decode(
  "UklGRlQAAABXRUJQVlA4TEcAAAAvE8ACAF9AkG0jsBrcn/QQQoIUV7MIZFO8p9X8F2EdOmD+AIS07WQKU5jCFFJIIYUUUkghhfwuQ0T/M5AoNAYmFjYOLh4+AAA=",
);
const alpha = decode(
  "UklGRoYAAABXRUJQVlA4WAoAAAAQAAAAEwAACwAAQUxQSBYAAAABDzD/ERGCSNumbP4Nn99BRP8D6wAAVlA4IEoAAAAwAwCdASoUAAwAPpE4l0eloyIhMAgAsBIJYgC7Ef/gWsEAAP7rt6/+QY8vlfODezPBuYvy7fpxVz7eD0ok+x4QojvI5/8p12fAAA==",
);
const animated = decode(
  "UklGRrIAAABXRUJQVlA4WAoAAAACAAAADwAACwAAQU5JTQYAAAD/////AABBTk1GPAAAAAAAAAAAAA8AAAsAAMgAAAJWUDggJAAAAFABAJ0BKhAADAACADQlAE6AKAAA/vnnA8XdiOMnh1VT19+gAEFOTUZCAAAAAAAAAAAADwAACwAAyAAAAFZQOCAqAAAAlAEAnQEqEAAMAAAANCWgAnS6AAOYAP7uvZ/+dg/bz9m+9L9XYnwoLAAA",
);

Deno.test("recognizes actual lossy, lossless and transparent still WebP files", () => {
  for (const image of [lossy, lossless, alpha]) {
    equal(validStaticWebp(image), true);
  }
});

Deno.test("rejects animated, incomplete and mislabeled WebP data", () => {
  equal(validStaticWebp(animated), false);
  equal(validStaticWebp(lossy.slice(0, -1)), false);
  equal(
    validStaticWebp(new TextEncoder().encode("RIFF    WEBP not an image")),
    false,
  );
  const appended = new Uint8Array(lossy.length + 2);
  appended.set(lossy);
  equal(validStaticWebp(appended), false);
});

Deno.test("enforces both compressed chunk bounds and the decoded pixel ceiling", () => {
  const invalidLength = lossy.slice();
  new DataView(invalidLength.buffer).setUint32(16, 0xffffffff, true);
  equal(validStaticWebp(invalidLength), false);
  const largeCanvas = lossless.slice();
  new DataView(largeCanvas.buffer).setUint32(21, 0x0fffffff, true);
  equal(validStaticWebp(largeCanvas), false);
});
