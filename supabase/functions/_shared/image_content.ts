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
