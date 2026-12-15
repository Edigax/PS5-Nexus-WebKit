#!/usr/bin/env python3
"""Run the actual embedded downloader with mocked release responses; no network."""
import contextlib
import hashlib
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

SHELL = (Path(__file__).parent / "download_deps.sh").read_text()
CODE = SHELL.split("<<'PY'\n", 1)[1].split("\nPY\n", 1)[0]
TAG = "ps5-nexus-loader-v1.0.0"
DATA = b"fixture ELF bytes"
HASH = hashlib.sha256(DATA).hexdigest()

class Response(io.BytesIO):
    headers = {}

class DependencyTests(unittest.TestCase):
    def run_case(self, *, cache=None, digest=HASH, sums=False, offline=False, tag=TAG, corrupt=False):
        with tempfile.TemporaryDirectory() as tmp:
            dest = Path(tmp) / "autoload.elf"
            if cache is not None:
                dest.write_bytes(cache)
                Path(str(dest) + '.sha256').write_text(TAG + ' ' + hashlib.sha256(cache).hexdigest())
            asset = {'name': TAG + '.elf', 'browser_download_url': 'https://example.test/elf'}
            if digest is not None: asset['digest'] = 'sha256:' + digest
            assets = [asset]
            if sums: assets.append({'name': 'sha256sums.txt', 'browser_download_url': 'https://example.test/sums'})
            release = {'tag_name': tag, 'assets': assets}
            def urlopen(req, timeout):
                if offline: raise OSError('offline')
                if req.full_url.endswith('/elf'): return Response(b'bad' if corrupt else DATA)
                if req.full_url.endswith('/sums'): return Response((HASH + '  ' + TAG + '.elf\n').encode())
                return Response(json.dumps(release).encode())
            error = None
            with patch('sys.argv', ['download', 'Edigax/PS5-Nexus-Loader', TAG, str(dest)]), patch('urllib.request.urlopen', side_effect=urlopen), patch('time.sleep'), contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                try: exec(compile(CODE, '<downloader>', 'exec'), {'__name__':'__main__'})
                except SystemExit as exc:
                    if exc.code not in (0, None): error = exc
            return error, dest.read_bytes() if dest.exists() else None
    def test_published_digest(self):
        error, data = self.run_case(); self.assertIsNone(error); self.assertEqual(data, DATA)
    def test_checksum_file_fallback(self):
        error, data = self.run_case(digest=None, sums=True); self.assertIsNone(error); self.assertEqual(data, DATA)
    def test_missing_checksum_refused(self):
        error, data = self.run_case(digest=None); self.assertIsNotNone(error); self.assertIsNone(data)
    def test_corruption_preserves_old_cache(self):
        error, data = self.run_case(cache=b'old', corrupt=True); self.assertIsNotNone(error); self.assertEqual(data, b'old')
    def test_offline_cache_not_silently_trusted(self):
        error, data = self.run_case(cache=DATA, offline=True); self.assertIsNotNone(error); self.assertEqual(data, DATA)
    def test_wrong_tag_rejected(self):
        error, data = self.run_case(tag='wrong'); self.assertIsNotNone(error); self.assertIsNone(data)
    def test_stale_sidecar_does_not_pin_old_loader(self):
        error, data = self.run_case(cache=b'old'); self.assertIsNone(error); self.assertEqual(data, DATA)

if __name__ == '__main__': unittest.main()
