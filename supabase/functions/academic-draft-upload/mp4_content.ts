import { createHash } from "node:crypto";

const maxMetadataBytes = 2 * 1024 * 1024;
const mp4Brands = new Set([
  "isom",
  "iso2",
  "iso4",
  "iso5",
  "iso6",
  "avc1",
  "mp41",
  "mp42",
  "M4V ",
]);
const ascii = new TextDecoder("ascii");

export class InvalidDraftVideo extends Error {}

class VideoReader {
  private chunk: Uint8Array = new Uint8Array(0);
  private offset = 0;
  private readonly hash = createHash("sha256");
  private readonly reader: ReadableStreamDefaultReader<Uint8Array>;

  constructor(reader: ReadableStreamDefaultReader<Uint8Array>) {
    this.reader = reader;
  }

  async consume(count: number, capture: boolean): Promise<Uint8Array> {
    const output = new Uint8Array(capture ? count : 0);
    let consumed = 0;
    while (consumed < count) {
      if (this.offset === this.chunk.length) {
        const next = await this.reader.read();
        if (next.done) throw new InvalidDraftVideo();
        this.chunk = next.value;
        this.offset = 0;
        continue;
      }
      const length = Math.min(
        count - consumed,
        this.chunk.length - this.offset,
      );
      const part = this.chunk.subarray(this.offset, this.offset + length);
      this.hash.update(part);
      if (capture) output.set(part, consumed);
      this.offset += length;
      consumed += length;
    }
    return output;
  }

  async finish(): Promise<string> {
    if (this.offset !== this.chunk.length) throw new InvalidDraftVideo();
    let next = await this.reader.read();
    while (!next.done && next.value.length === 0) {
      next = await this.reader.read();
    }
    if (!next.done) throw new InvalidDraftVideo();
    return this.hash.digest("hex");
  }
}

const uint32 = (bytes: Uint8Array) =>
  new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength).getUint32(0);

function boxLength(
  header: Uint8Array,
  remaining: number,
  extended?: Uint8Array,
): number {
  const length = uint32(header);
  if (length === 0) return remaining;
  if (length !== 1) return length;
  if (!extended || extended.length !== 8) throw new InvalidDraftVideo();
  const wide = new DataView(extended.buffer, extended.byteOffset, 8)
    .getBigUint64(0);
  if (wide > BigInt(remaining)) throw new InvalidDraftVideo();
  return Number(wide);
}

type Box = { type: string; body: Uint8Array };
function* boxes(bytes: Uint8Array): Generator<Box> {
  let offset = 0;
  for (let count = 0; offset < bytes.length; count++) {
    const remaining = bytes.length - offset;
    if (remaining < 8 || count >= 4096) throw new InvalidDraftVideo();
    const header = bytes.subarray(offset, offset + 8);
    const wide = uint32(header) === 1;
    const headerSize = wide ? 16 : 8;
    const extended = wide ? bytes.subarray(offset + 8, offset + 16) : undefined;
    const length = boxLength(header, remaining, extended);
    if (length < headerSize || length > remaining) {
      throw new InvalidDraftVideo();
    }
    yield {
      type: ascii.decode(header.subarray(4)),
      body: bytes.subarray(offset + headerSize, offset + length),
    };
    offset += length;
  }
}

function child(bytes: Uint8Array, type: string): Uint8Array | undefined {
  let result;
  for (const box of boxes(bytes)) {
    if (box.type === type && result === undefined) result = box.body;
  }
  return result;
}

function isAvcSample(sample: Box): boolean {
  if (
    (sample.type !== "avc1" && sample.type !== "avc3") ||
    sample.body.length < 78
  ) return false;
  const configuration = child(sample.body.subarray(78), "avcC");
  return configuration !== undefined && configuration.length >= 7 &&
    configuration[0] === 1;
}

function containsAvcVideo(movie: Uint8Array): boolean {
  let video = false;
  for (const track of boxes(movie)) {
    if (track.type !== "trak") continue;
    const media = child(track.body, "mdia");
    const handler = media && child(media, "hdlr");
    if (
      !media || !handler || ascii.decode(handler.subarray(8, 12)) !== "vide"
    ) continue;
    const information = child(media, "minf");
    const sampleTable = information && child(information, "stbl");
    const description = sampleTable && child(sampleTable, "stsd");
    if (!description || description.length < 8) return false;
    let entryCount = 0;
    for (const sample of boxes(description.subarray(8))) {
      if (!isAvcSample(sample)) return false;
      entryCount++;
    }
    if (entryCount === 0 || entryCount !== uint32(description.subarray(4))) {
      return false;
    }
    video = true;
  }
  return video;
}

/** Checks the MP4 container and declared AVC tracks while hashing the byte stream. */
export async function verifyDraftMp4(
  stream: ReadableStream<Uint8Array>,
  byteCount: number,
): Promise<string> {
  const reader = stream.getReader();
  const input = new VideoReader(reader);
  let remaining = byteCount;
  let video = false;
  let media = false;
  try {
    for (let count = 0; remaining > 0; count++) {
      if (remaining < 8 || count >= 4096) throw new InvalidDraftVideo();
      const header = await input.consume(8, true);
      const type = ascii.decode(header.subarray(4));
      const wide = uint32(header) === 1;
      if (wide && remaining < 16) throw new InvalidDraftVideo();
      const extended = wide ? await input.consume(8, true) : undefined;
      const headerSize = wide ? 16 : 8;
      const length = boxLength(header, remaining, extended);
      if (
        length < headerSize || length > remaining ||
        (count === 0 && type !== "ftyp")
      ) {
        throw new InvalidDraftVideo();
      }
      const bodySize = length - headerSize;
      switch (type) {
        case "ftyp": {
          if (count !== 0 || bodySize < 8 || bodySize > 4096) {
            throw new InvalidDraftVideo();
          }
          const body = await input.consume(bodySize, true);
          if (!mp4Brands.has(ascii.decode(body.subarray(0, 4)))) {
            throw new InvalidDraftVideo();
          }
          break;
        }
        case "moov":
          if (
            video || bodySize > maxMetadataBytes ||
            !containsAvcVideo(await input.consume(bodySize, true))
          ) throw new InvalidDraftVideo();
          video = true;
          break;
        default:
          await input.consume(bodySize, false);
          if (type === "mdat" && bodySize > 0) media = true;
      }
      remaining -= length;
    }
    if (!video || !media) throw new InvalidDraftVideo();
    return await input.finish();
  } finally {
    try {
      await reader.cancel();
    } finally {
      reader.releaseLock();
    }
  }
}
