#!/usr/bin/env python3
"""Build or verify the downloadable, single-skill ZIP for ChatGPT."""

from __future__ import annotations

import argparse
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile, ZipInfo

from install import NAME, ROOT, package_files
from install_for_agent import verify_source


def archive_bytes(source: Path) -> bytes:
    verify_source(source)
    buffer = BytesIO()
    with ZipFile(buffer, "w") as archive:
        for relative, data in sorted(package_files(source).items()):
            # A fixed timestamp, Unix permissions and stored bytes make the
            # archive identical across filesystems and compression libraries.
            entry = ZipInfo(f"{NAME}/{relative}", date_time=(1980, 1, 1, 0, 0, 0))
            entry.create_system = 3
            entry.external_attr = 0o100644 << 16
            archive.writestr(entry, data)
    return buffer.getvalue()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verify without rewriting the archive")
    args = parser.parse_args()
    output = ROOT / "downloads" / f"{NAME}.zip"
    try:
        expected = archive_bytes(ROOT)
        if args.check:
            if not output.is_file() or output.read_bytes() != expected:
                parser.exit(1, "Download is missing or out of date; run scripts/package_chatgpt.py\n")
            print("Verified downloads/im-poet.zip")
        else:
            output.parent.mkdir(parents=True, exist_ok=True)
            output.write_bytes(expected)
            print("Built downloads/im-poet.zip")
    except (OSError, ValueError) as exc:
        parser.exit(1, f"Packaging stopped: {exc}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
