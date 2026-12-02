"""Deterministic, synthetic files for the real local browser attachment workflow."""
import math
from pathlib import Path
import struct
import wave
import zlib


def _png_chunk(kind, contents):
    return struct.pack(">I", len(contents)) + kind + contents + struct.pack(">I", zlib.crc32(kind + contents))


def _document():
    content = b"BT /F1 12 Tf 20 80 Td (Synthetic HORUS attachment fixture) Tj ET"
    objects = [
        b"<< /Type /Catalog /Pages 2 0 R >>",
        b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
        b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 300 120] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>",
        b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>",
        b"<< /Length " + str(len(content)).encode() + b" >>\nstream\n" + content + b"\nendstream",
    ]
    document = bytearray(b"%PDF-1.4\n")
    offsets = [0]
    for index, contents in enumerate(objects, 1):
        offsets.append(len(document))
        document.extend(f"{index} 0 obj\n".encode() + contents + b"\nendobj\n")
    xref = len(document)
    document.extend(b"xref\n0 6\n0000000000 65535 f \n")
    for offset in offsets[1:]:
        document.extend(f"{offset:010d} 00000 n \n".encode())
    document.extend(f"trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n{xref}\n%%EOF\n".encode())
    return document


def create_browser_media(directory):
    directory = Path(directory)
    image = directory / "browser-fixture.png"
    image.write_bytes(
        b"\x89PNG\r\n\x1a\n"
        + _png_chunk(b"IHDR", struct.pack(">IIBBBBB", 64, 32, 8, 2, 0, 0, 0))
        + _png_chunk(b"IDAT", zlib.compress((b"\x00" + b"\x08\x1c\x3b" * 64) * 32))
        + _png_chunk(b"IEND", b"")
    )
    document = directory / "browser-document.pdf"
    document.write_bytes(_document())
    audio = directory / "browser-audio.wav"
    with wave.open(str(audio), "wb") as output:
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(16000)
        output.writeframes(b"".join(struct.pack("<h", round(8000 * math.sin(2 * math.pi * 440 * index / 16000))) for index in range(16000)))
    return {
        "HORUS_BROWSER_MEDIA_FILE": str(image),
        "HORUS_BROWSER_DOCUMENT_FILE": str(document),
        "HORUS_BROWSER_AUDIO_FILE": str(audio),
    }
