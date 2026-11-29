export const maxTextBytes = 512 * 1024;

export function validTextContent(bytes: Uint8Array): boolean {
  if (bytes.length === 0 || bytes.length > maxTextBytes) return false;
  try {
    const decoded = new TextDecoder("utf-8", { fatal: true }).decode(bytes);
    // Horizontal tab, line feed and carriage return are valid document text.
    return decoded.length > 0 &&
      !/[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f-\u009f]/u.test(decoded);
  } catch (error) {
    if (error instanceof TypeError) return false;
    throw error;
  }
}
