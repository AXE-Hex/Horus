import { inspectContent } from "./content.ts";
function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw Error(message);
}
function rejected(bytes: Uint8Array, mime: string) {
  let denied = false;
  try {
    inspectContent(bytes, mime);
  } catch {
    denied = true;
  }
  assert(denied, `Invalid ${mime} must be rejected`);
}
Deno.test("type verification rejects extension-only and active-content disguises", () => {
  const bytes = new TextEncoder().encode("<script>untrusted</script>");
  for (
    const mime of [
      "image/png",
      "image/jpeg",
      "image/webp",
      "application/pdf",
      "video/mp4",
      "video/webm",
      "audio/wav",
      "audio/ogg",
    ]
  ) rejected(bytes, mime);
  rejected(new Uint8Array(25 * 1024 * 1024 + 1), "text/plain");
  rejected(new Uint8Array([0, 1, 2, 3]), "text/plain");
});
Deno.test("text and complete PDF containers are accepted without claiming malware scanning", () => {
  inspectContent(
    new TextEncoder().encode("Synthetic academic notes"),
    "text/plain",
  );
  inspectContent(
    new TextEncoder().encode("%PDF-1.7\n1 0 obj<</Type/Catalog>>endobj\n%%EOF"),
    "application/pdf",
  );
  rejected(new TextEncoder().encode("%PDF-1.7\ntruncated"), "application/pdf");
});
Deno.test("PCM voice duration is computed from verified audio structure", () => {
  const bytes = new Uint8Array(44 + 32000);
  const view = new DataView(bytes.buffer);
  const word = (offset: number, s: string) =>
    bytes.set(new TextEncoder().encode(s), offset);
  word(0, "RIFF");
  view.setUint32(4, bytes.length - 8, true);
  word(8, "WAVE");
  word(12, "fmt ");
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true);
  view.setUint16(22, 1, true);
  view.setUint32(24, 16000, true);
  view.setUint32(28, 32000, true);
  view.setUint16(32, 2, true);
  view.setUint16(34, 16, true);
  word(36, "data");
  view.setUint32(40, 32000, true);
  assert(
    inspectContent(bytes, "audio/wav").durationMs === 1000,
    "duration must be server derived",
  );
  view.setUint32(40, 64000, true);
  rejected(bytes, "audio/wav");
});
Deno.test("MP4 parser rejects truncated or empty containers", () => {
  rejected(
    new TextEncoder().encode("0000ftypisom0000moov0000mdat"),
    "video/mp4",
  );
});

Deno.test("image signatures alone cannot promote corrupt image containers", () => {
  // Complete known one-pixel PNG with valid per-chunk CRCs.
  const png = Uint8Array.from(
    atob(
      "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGPgkLEGAACPAGBjEWITAAAAAElFTkSuQmCC",
    ),
    (c) => c.charCodeAt(0),
  );
  // The validator must reject corruption and header-only signatures.
  inspectContent(png, "image/png");
  const broken = png.slice();
  broken[broken.length - 1] ^= 1;
  rejected(broken, "image/png");
  rejected(png.subarray(0, 33), "image/png");
  rejected(new Uint8Array([255, 216, 255, 217]), "image/jpeg");
});
