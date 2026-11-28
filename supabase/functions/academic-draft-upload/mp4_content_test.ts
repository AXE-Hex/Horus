import { createHash } from "node:crypto";
import { InvalidDraftVideo, verifyDraftMp4 } from "./mp4_content.ts";

function join(...parts: Uint8Array[]): Uint8Array {
  const data = new Uint8Array(
    parts.reduce((length, part) => length + part.length, 0),
  );
  let offset = 0;
  for (const part of parts) {
    data.set(part, offset);
    offset += part.length;
  }
  return data;
}

const ascii = (text: string) => new TextEncoder().encode(text);

function number(value: number) {
  const bytes = new Uint8Array(4);
  new DataView(bytes.buffer).setUint32(0, value);
  return bytes;
}

const box = (label: string, ...body: Uint8Array[]) =>
  join(
    number(body.reduce((length, part) => length + part.length, 8)),
    ascii(label),
    ...body,
  );

function fixture(codec = "avc1", handler = "vide") {
  const sample = box(
    codec,
    new Uint8Array(78),
    box("avcC", Uint8Array.of(1, 66, 0, 30, 255, 0, 0)),
  );
  const table = box("stbl", box("stsd", number(0), number(1), sample));
  const track = box(
    "trak",
    box(
      "mdia",
      box("hdlr", new Uint8Array(8), ascii(handler)),
      box("minf", table),
    ),
  );
  return join(
    box("ftyp", ascii("isom"), number(0)),
    box("moov", track),
    box("mdat", Uint8Array.of(1, 2, 3)),
  );
}

function stream(bytes: Uint8Array) {
  let offset = 0;
  return new ReadableStream<Uint8Array>({
    pull(controller) {
      if (offset >= bytes.length) controller.close();
      else {
        controller.enqueue(bytes.subarray(offset, offset + 3));
        offset += 3;
      }
    },
  });
}

Deno.test("valid AVC track structure hashes exact single-stream bytes across box boundaries", async () => {
  const bytes = fixture();
  const digest = await verifyDraftMp4(stream(bytes), bytes.length);
  if (digest !== createHash("sha256").update(bytes).digest("hex")) {
    throw new Error("Unexpected digest");
  }
});

for (
  const [name, bytes, delta] of [
    ["non-AVC codec", fixture("hvc1"), 0],
    ["audio-only declaration", fixture("avc1", "soun"), 0],
    ["truncated stream", fixture(), 1],
    ["undeclared trailing bytes", fixture(), -1],
    ["empty media data", join(fixture().subarray(0, -11), box("mdat")), 0],
  ] as const
) {
  Deno.test(name + " is rejected as an invalid draft video", async () => {
    try {
      await verifyDraftMp4(stream(bytes), bytes.length + delta);
    } catch (error) {
      if (error instanceof InvalidDraftVideo) return;
      throw error;
    }
    throw new Error("Unexpected validation success");
  });
}
