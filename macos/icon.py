"""Prefer the artwork shipped in the existing VimTip Windows distribution."""
import io
import pathlib
import sys
import zipfile

def artwork(data, depth=0):
    with zipfile.ZipFile(data) as archive:
        entries = sorted(archive.infolist(), key=lambda item: ("vimtip" not in pathlib.Path(item.filename).name.lower(), len(item.filename)))
        for item in entries:
            if item.filename.lower().endswith(".ico") and item.file_size <= 4_000_000:
                return archive.read(item)
        if depth < 3:
            for item in entries:
                if item.filename.lower().endswith(".zip") and item.file_size <= 24_000_000:
                    result = artwork(io.BytesIO(archive.read(item)), depth + 1)
                    if result:
                        return result

for path in sorted(pathlib.Path("..").glob("VimTip-*-Windows-x64.zip"), reverse=True):
    icon = artwork(path)
    if icon:
        pathlib.Path(sys.argv[1]).write_bytes(icon)
        break
