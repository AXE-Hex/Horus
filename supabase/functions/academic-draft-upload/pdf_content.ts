const decoder = new TextDecoder("ascii");
const header = /^%PDF-(?:1\.[0-7]|2\.0)(?:\r\n|\r|\n)/;
const trailer =
  /(?:\r\n|\r|\n)startxref[ \t]*(?:\r\n|\r|\n)([0-9]{1,10})[ \t]*(?:\r\n|\r|\n)%%EOF[ \t\r\n]*$/;
const crossReferenceTable = /^xref[ \t\r\n]+[0-9]+[ \t]+[0-9]+(?:\r\n|\r|\n)/;
const indirectObject = /^[1-9][0-9]*[ \t]+[0-9]+[ \t]+obj[ \t\r\n]+<</;

/** Verifies the version and final cross-reference location, without decoding any PDF objects. */
export function validPdfContainer(bytes: Uint8Array): boolean {
  if (!header.test(decoder.decode(bytes.subarray(0, 16)))) return false;

  const tailOffset = Math.max(0, bytes.length - 2048);
  const match = trailer.exec(decoder.decode(bytes.subarray(tailOffset)));
  if (!match) return false;
  const xrefOffset = Number(match[1]);
  const trailerOffset = tailOffset + match.index;
  if (xrefOffset < 9 || xrefOffset >= trailerOffset) return false;

  const xref = decoder.decode(
    bytes.subarray(xrefOffset, Math.min(trailerOffset, xrefOffset + 4096)),
  );
  if (crossReferenceTable.test(xref)) return true;
  if (!indirectObject.test(xref)) return false;
  const streamStart = /(?:\r\n|\r|\n)stream(?:\r\n|\r|\n)/.exec(xref);
  return streamStart !== null &&
    /\/Type[ \t\r\n]*\/XRef(?=[ \t\r\n\/>])/.test(
      xref.slice(0, streamStart.index),
    );
}
