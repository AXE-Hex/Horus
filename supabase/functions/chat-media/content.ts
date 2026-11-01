import { validJpeg, validPng } from "./image_content.ts";
const text = (bytes: Uint8Array, start: number, length: number) =>
  String.fromCharCode(...bytes.subarray(start, start + length));
const matches = (bytes: Uint8Array, signature: number[], offset = 0) =>
  signature.every((byte, index) => bytes[offset + index] === byte);

function officeArchive(bytes: Uint8Array, mime: string): boolean {
  const suffix = mime.split(".").at(-2);
  const required = suffix === "wordprocessingml"
    ? "word/document.xml"
    : suffix === "presentationml"
    ? "ppt/presentation.xml"
    : "xl/workbook.xml";
  if (!matches(bytes, [80, 75, 3, 4])) return false;
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  let entries = 0;
  let expanded = 0;
  const filenames = new Set<string>();
  for (let offset = 0; offset + 46 <= bytes.length; offset++) {
    if (!matches(bytes, [80, 75, 1, 2], offset)) continue;
    const flags = view.getUint16(offset + 8, true);
    const compressed = view.getUint32(offset + 20, true);
    const uncompressed = view.getUint32(offset + 24, true);
    const length = view.getUint16(offset + 28, true);
    if (
      ++entries > 10000 || flags & 1 || offset + 46 + length > bytes.length ||
      uncompressed > 50 * 1024 * 1024 ||
      uncompressed > Math.max(1, compressed) * 100
    ) return false;
    const filename = new TextDecoder("utf-8", { fatal: true }).decode(
      bytes.subarray(offset + 46, offset + 46 + length),
    );
    if (
      filename.startsWith("/") || filename.includes("\\") ||
      filename.split("/").includes("..") ||
      /[\x00-\x1f:]/.test(filename) || filename.endsWith("vbaProject.bin")
    ) return false;
    expanded += uncompressed;
    if (expanded > 200 * 1024 * 1024) return false;
    filenames.add(filename);
    offset += 45 + length;
  }
  return filenames.has("[Content_Types].xml") && filenames.has(required);
}

export function inspectContent(
  bytes: Uint8Array,
  mime: string,
): { durationMs?: number } {
  if (bytes.length === 0 || bytes.length > 25 * 1024 * 1024) {
    throw Error("invalid_content");
  }
  let valid = false;
  let durationMs: number | undefined;
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  switch (mime) {
    case "image/png":
      valid = validPng(bytes);
      break;
    case "image/jpeg":
      valid = validJpeg(bytes);
      break;
    case "image/webp":
      valid = bytes.length >= 20 && text(bytes, 0, 4) === "RIFF" &&
        text(bytes, 8, 4) === "WEBP" &&
        view.getUint32(4, true) + 8 === bytes.length;
      break;
    case "application/pdf":
      valid = text(bytes, 0, 5) === "%PDF-" &&
        new TextDecoder().decode(
          bytes.subarray(Math.max(0, bytes.length - 1024)),
        ).includes("%%EOF");
      break;
    case "text/plain":
      valid = !bytes.includes(0) &&
        !/[\x00-\x08\x0b\x0c\x0e-\x1f]/.test(
          new TextDecoder("utf-8", { fatal: true }).decode(bytes),
        );
      break;
    case "audio/wav": {
      if (
        bytes.length < 44 || text(bytes, 0, 4) !== "RIFF" ||
        text(bytes, 8, 4) !== "WAVE" ||
        view.getUint32(4, true) + 8 !== bytes.length
      ) break;
      let rate = 0;
      let audioBytes = 0;
      for (let offset = 12; offset + 8 <= bytes.length;) {
        const size = view.getUint32(offset + 4, true);
        if (offset + 8 + size > bytes.length) break;
        const chunk = text(bytes, offset, 4);
        if (chunk === "fmt " && size >= 16) {
          const channels = view.getUint16(offset + 10, true);
          const frequency = view.getUint32(offset + 12, true);
          if (
            view.getUint16(offset + 8, true) !== 1 ||
            ![1, 2].includes(channels) ||
            frequency < 8000 || frequency > 96000 ||
            view.getUint16(offset + 22, true) !== 16
          ) break;
          rate = frequency * channels * 2;
        }
        if (chunk === "data") audioBytes += size;
        offset += 8 + size + (size % 2);
      }
      durationMs = rate > 0 ? Math.round(audioBytes / rate * 1000) : 0;
      valid = durationMs > 0 && durationMs <= 7200000;
      break;
    }
    case "audio/mpeg":
      valid = bytes.length > 10 &&
        (text(bytes, 0, 3) === "ID3" ||
          (bytes[0] === 255 && (bytes[1] & 224) === 224));
      break;
    case "audio/ogg":
      valid = bytes.length > 32 && text(bytes, 0, 4) === "OggS" &&
        bytes[4] === 0;
      break;
    case "audio/webm":
    case "video/webm":
      valid = bytes.length > 32 && matches(bytes, [26, 69, 223, 163]) &&
        new TextDecoder().decode(
          bytes.subarray(0, Math.min(1024, bytes.length)),
        ).includes("webm");
      break;
    case "video/mp4": {
      let fileType = false;
      let movie = false;
      let media = false;
      let offset = 0;
      while (offset + 8 <= bytes.length) {
        let length = view.getUint32(offset);
        const type = text(bytes, offset + 4, 4);
        if (length === 1) {
          if (offset + 16 > bytes.length) break;
          const large = view.getBigUint64(offset + 8);
          if (large > BigInt(bytes.length)) break;
          length = Number(large);
        }
        if (length === 0) length = bytes.length - offset;
        if (length < 8 || offset + length > bytes.length) break;
        if (type === "ftyp" && length >= 16) fileType = true;
        if (type === "moov") movie = true;
        if (type === "mdat") media = true;
        offset += length;
      }
      valid = offset === bytes.length && fileType && movie && media;
      break;
    }
    default:
      if (mime.startsWith("application/vnd.openxmlformats-officedocument.")) {
        valid = officeArchive(bytes, mime);
      }
  }
  if (!valid) throw Error("invalid_content");
  return { durationMs };
}

export async function contentDigest(bytes: Uint8Array): Promise<string> {
  const hash = await crypto.subtle.digest(
    "SHA-256",
    bytes as Uint8Array<ArrayBuffer>,
  );
  return Array.from(
    new Uint8Array(hash),
    (byte) => byte.toString(16).padStart(2, "0"),
  ).join("");
}
