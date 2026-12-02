"""Check the GitHub download users import into their ChatGPT account."""

from io import BytesIO
import hashlib
import json
from pathlib import Path
import sys
import unittest
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
from package_chatgpt import archive_bytes


class ChatGPTPackageTests(unittest.TestCase):
    def test_published_download_is_current_and_contains_one_complete_skill(self):
        content = (ROOT / "downloads/im-poet.zip").read_bytes()
        self.assertEqual(content, archive_bytes(ROOT))
        manifest = json.loads((ROOT / "VERSION.json").read_bytes())
        with ZipFile(BytesIO(content)) as archive:
            names = ["im-poet/" + path for path in [*manifest["sha256"], "LICENSE", "VERSION.json"]]
            self.assertEqual(archive.namelist(), sorted(names))
            for relative, digest in manifest["sha256"].items():
                self.assertEqual(hashlib.sha256(archive.read("im-poet/" + relative)).hexdigest(), digest)
            for relative in ["LICENSE", "VERSION.json"]:
                self.assertEqual(archive.read("im-poet/" + relative), (ROOT / relative).read_bytes())


if __name__ == "__main__":
    unittest.main()
