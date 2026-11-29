// Bounded structural validation, not malware scanning or a replacement decoder.
const pixelsAllowed = (width: number, height: number) =>
  width > 0 && height > 0 && width * height <= 40000000;
const crcTable = Array.from({ length: 256 }, (_, value) => {
  let crc = value;
  for (let bit = 0; bit < 8; bit++) {
    crc = (crc & 1) ? 0xedb88320 ^ (crc >>> 1) : crc >>> 1;
  }
  return crc >>> 0;
});
function crc32(bytes: Uint8Array): number {
  let crc = 0xffffffff;
  for (const byte of bytes) crc = crcTable[(crc ^ byte) & 255] ^ (crc >>> 8);
  return (crc ^ 0xffffffff) >>> 0;
}
export function validPng(bytes: Uint8Array): boolean {
  if (
    bytes.length < 57 ||
    ![137, 80, 78, 71, 13, 10, 26, 10].every((v, i) => bytes[i] === v)
  ) return false;
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  let offset = 8;
  let header = false;
  let data = false;
  while (offset + 12 <= bytes.length) {
    const length = view.getUint32(offset);
    if (length > bytes.length - offset - 12) return false;
    const type = String.fromCharCode(...bytes.subarray(offset + 4, offset + 8));
    if (
      view.getUint32(offset + 8 + length) !==
        crc32(bytes.subarray(offset + 4, offset + 8 + length))
    ) return false;
    if (!header) {
      if (
        type !== "IHDR" || length !== 13 ||
        !pixelsAllowed(view.getUint32(offset + 8), view.getUint32(offset + 12))
      ) return false;
      header = true;
    } else if (type === "IHDR") return false;
    if (type === "IDAT" && length > 0) data = true;
    offset += length + 12;
    if (type === "IEND") return data && length === 0 && offset === bytes.length;
  }
  return false;
}
export function validJpeg(bytes: Uint8Array): boolean {
  if (bytes.length < 20 || bytes[0] !== 255 || bytes[1] !== 216) return false;
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  let frame = false;
  let scan = false;
  let offset = 2;
  while (offset < bytes.length) {
    if (bytes[offset++] !== 255) return false;
    while (bytes[offset] === 255) offset++;
    const marker = bytes[offset++];
    if (marker === 217) return frame && scan && offset === bytes.length;
    if (marker === 0 || marker === 216 || marker === undefined) return false;
    if (marker >= 208 && marker <= 215) continue;
    if (offset + 2 > bytes.length) return false;
    const length = view.getUint16(offset);
    if (length < 2 || offset + length > bytes.length) return false;
    if (
      [192, 193, 194, 195, 197, 198, 199, 201, 202, 203, 205, 206, 207]
        .includes(marker)
    ) {
      if (
        length < 8 ||
        !pixelsAllowed(view.getUint16(offset + 5), view.getUint16(offset + 3))
      ) return false;
      frame = true;
    }
    offset += length;
    if (marker === 218) {
      if (!frame) return false;
      scan = true;
      // Skip entropy data, stuffed bytes and restart markers until next segment.
      while (offset < bytes.length) {
        if (bytes[offset] !== 255) {
          offset++;
          continue;
        }
        if (
          bytes[offset + 1] === 0 ||
          (bytes[offset + 1] >= 208 && bytes[offset + 1] <= 215)
        ) {
          offset += 2;
          continue;
        }
        break;
      }
    }
  }
  return false;
}

// RIFF and bitstream headers are checked before private Storage receives a still WebP.
export function validStaticWebp(bytes: Uint8Array): boolean {
  if (bytes.length < 26) return false;
  const view = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  const fourCC = (offset: number) =>
    String.fromCharCode(...bytes.subarray(offset, offset + 4));
  if (
    fourCC(0) !== "RIFF" || fourCC(8) !== "WEBP" ||
    view.getUint32(4, true) !== bytes.length - 8
  ) return false;
  let canvas: { width: number; height: number } | undefined;
  let image: { width: number; height: number } | undefined;
  const seen = new Set<string>();
  let flags = 0;
  for (let cursor = 12; cursor < bytes.length;) {
    if (cursor + 8 > bytes.length) return false;
    const chunk = fourCC(cursor);
    const length = view.getUint32(cursor + 4, true);
    const data = cursor + 8;
    const end = data + length;
    const next = end + (length % 2);
    if (
      seen.has(chunk) || next > bytes.length ||
      (next !== end && bytes[end] !== 0)
    ) return false;
    seen.add(chunk);
    if (chunk === "VP8X") {
      if (cursor !== 12 || length !== 10) return false;
      flags = bytes[data];
      if (
        (flags & 0xc3) !== 0 || bytes[data + 1] !== 0 ||
        bytes[data + 2] !== 0 || bytes[data + 3] !== 0
      ) return false;
      const readDimension = (offset: number) =>
        1 + bytes[offset] + (bytes[offset + 1] << 8) +
        (bytes[offset + 2] << 16);
      canvas = {
        width: readDimension(data + 4),
        height: readDimension(data + 7),
      };
      if (!pixelsAllowed(canvas.width, canvas.height)) return false;
    } else if (chunk === "VP8L") {
      if (image || seen.has("ALPH") || length <= 5 || bytes[data] !== 0x2f) {
        return false;
      }
      const bits = view.getUint32(data + 1, true);
      if ((bits >>> 29) !== 0) return false;
      image = {
        width: (bits & 0x3fff) + 1,
        height: ((bits >>> 14) & 0x3fff) + 1,
      };
    } else if (chunk === "VP8 ") {
      if (
        image || length <= 10 || (bytes[data] & 1) !== 0 ||
        bytes[data + 3] !== 0x9d || bytes[data + 4] !== 0x01 ||
        bytes[data + 5] !== 0x2a
      ) return false;
      const frame = bytes[data] | (bytes[data + 1] << 8) |
        (bytes[data + 2] << 16);
      if ((frame >>> 5) === 0 || (frame >>> 5) > length - 10) return false;
      image = {
        width: view.getUint16(data + 6, true) & 0x3fff,
        height: view.getUint16(data + 8, true) & 0x3fff,
      };
    } else if (chunk === "ALPH") {
      if (!canvas || image || length < 2 || (flags & 0x10) === 0) return false;
    } else if (chunk === "ICCP" || chunk === "EXIF" || chunk === "XMP ") {
      if (!canvas || length === 0 || (chunk === "ICCP" && image)) return false;
    } else {
      return false;
    }
    cursor = next;
  }
  if (!image || !pixelsAllowed(image.width, image.height)) return false;
  if (!canvas) return seen.size === 1;
  if (canvas.width !== image.width || canvas.height !== image.height) {
    return false;
  }
  for (
    const [chunk, mask] of [["ICCP", 0x20], ["EXIF", 0x08], [
      "XMP ",
      0x04,
    ]] as const
  ) {
    if (seen.has(chunk) !== ((flags & mask) !== 0)) return false;
  }
  return seen.has("VP8L") || seen.has("ALPH") === ((flags & 0x10) !== 0);
}
