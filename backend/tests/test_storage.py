import os
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest.mock import patch
from urllib.parse import parse_qs, urlparse

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services import storage


def _parts(url: str):
    parsed = urlparse(url)
    name = parsed.path.rsplit("/", 1)[-1]
    query = parse_qs(parsed.query)
    return name, int(query["expires"][0]), query["sig"][0]


class StorageTests(unittest.TestCase):
    def test_upload_and_resolve(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(storage, "UPLOAD_DIR", Path(tmp)):
            url = storage.upload_image(b"abc", "logo.jpg", user_id=7, kind="logo")
            self.assertTrue(url.startswith("/api/images/logo/7/"))
            name, expires, sig = _parts(url)
            path = storage.resolve_image("logo", 7, name, expires, sig)
            self.assertIsNotNone(path)
            self.assertEqual(path.read_bytes(), b"abc")

            self.assertIsNone(storage.resolve_image("logo", 7, name, expires, sig + "x"))
            self.assertIsNone(storage.resolve_image("logo", 7, name, expires - 1, sig))
            self.assertIsNone(storage.resolve_image("logo", 7, "../x", expires, sig))
            self.assertIsNone(storage.resolve_image("logo", 8, name, expires, sig))

    def test_expired_url_rejected(self):
        with tempfile.TemporaryDirectory() as tmp, patch.object(storage, "UPLOAD_DIR", Path(tmp)):
            url = storage.upload_image(b"abc", "logo.jpg", user_id=1, kind="product")
            name, expires, sig = _parts(url)
            with patch.object(storage.time, "time", return_value=time.time() + storage.URL_TTL + 10):
                self.assertIsNone(storage.resolve_image("product", 1, name, expires, sig))


if __name__ == "__main__":
    unittest.main()
