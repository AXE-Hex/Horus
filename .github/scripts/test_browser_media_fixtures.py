"""The browser contract requires real image, document and non-silent audio files."""
from pathlib import Path
import struct
import tempfile
import unittest
import wave
from browser_media_fixtures import create_browser_media


class BrowserMediaFixturesTests(unittest.TestCase):
    def test_required_attachment_environment_contains_readable_valid_files(self):
        with tempfile.TemporaryDirectory() as directory:
            media = create_browser_media(directory)
            self.assertEqual(set(media), {"HORUS_BROWSER_MEDIA_FILE", "HORUS_BROWSER_DOCUMENT_FILE", "HORUS_BROWSER_AUDIO_FILE"})
            self.assertTrue(all(Path(path).is_file() for path in media.values()))
            self.assertTrue(Path(media["HORUS_BROWSER_MEDIA_FILE"]).read_bytes().startswith(b"\x89PNG\r\n\x1a\n"))
            pdf = Path(media["HORUS_BROWSER_DOCUMENT_FILE"]).read_bytes()
            xref = int(pdf.split(b"startxref\n")[1].splitlines()[0])
            self.assertTrue(pdf[xref:].startswith(b"xref\n"))
            self.assertIn(b"/Root 1 0 R", pdf)
            with wave.open(media["HORUS_BROWSER_AUDIO_FILE"], "rb") as audio:
                self.assertEqual((audio.getnchannels(), audio.getsampwidth(), audio.getframerate(), audio.getnframes()), (1, 2, 16000, 16000))
                samples = struct.unpack("<16000h", audio.readframes(16000))
                self.assertGreater(max(abs(sample) for sample in samples), 0)
