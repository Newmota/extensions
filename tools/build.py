"""Check and pack every extension under ext/ into dist/, with dist/index.json.

    python3 tools/build.py <newmota checkout>

ext/<id>/<id>.be is the main file; the other files of the folder, except README.md, become
members of <id>.next in name order. An extension with only its main file is published as
<id>.be.
"""

from __future__ import annotations

import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EXT = ROOT / "ext"
DIST = ROOT / "dist"
MANIFEST = "#@ extension:"
REQUIRES = "#@ requires:"


def fail(message: str) -> None:
    sys.exit(f"error: {message}")


def known_features(newmota: Path) -> set[str]:
    source = (newmota / "tools/newmota/features.py").read_text()
    return set(re.findall(r'"(USE_[A-Z0-9_]+)"', source))


def read_main(folder: Path, features: set[str]) -> tuple[dict, list[str]]:
    ext_id = folder.name
    main = folder / f"{ext_id}.be"
    if not main.is_file():
        fail(f"{folder.relative_to(ROOT)} has no {main.name}")
    lines = main.read_text().splitlines()
    if not lines or not lines[0].startswith(MANIFEST):
        fail(f"{main.relative_to(ROOT)}: the first line must be the manifest")
    try:
        manifest = json.loads(lines[0][len(MANIFEST) :])
    except json.JSONDecodeError as error:
        fail(f"{main.relative_to(ROOT)}: manifest: {error}")
    if manifest.get("id") != ext_id:
        fail(f"{main.relative_to(ROOT)}: id must be {ext_id!r}")
    if manifest.get("api") != 1:
        fail(f"{main.relative_to(ROOT)}: api must be 1")
    if type(manifest.get("version")) is not int:
        fail(f"{main.relative_to(ROOT)}: version must be an integer")
    if not isinstance(manifest.get("class"), str):
        fail(f"{main.relative_to(ROOT)}: class must be a string")
    requires: list[str] = []
    for line in lines:
        if line.startswith(REQUIRES):
            requires += [name.strip() for name in line[len(REQUIRES) :].split(",") if name.strip()]
    unknown = [name for name in requires if name not in features]
    if unknown:
        fail(f"{main.relative_to(ROOT)}: unknown features {', '.join(unknown)}")
    return manifest, requires


def pack(newmota: Path, folder: Path, package: Path) -> None:
    ext_id = folder.name
    others = sorted(
        path
        for path in folder.iterdir()
        if path.is_file()
        and path.name not in (f"{ext_id}.be", "README.md")
        and not path.name.startswith(".")
    )
    members = [folder / f"{ext_id}.be", *others]
    env = {**os.environ, "PYTHONPATH": str(newmota / "tools")}
    tool = [sys.executable, "-m", "newmota.ext_pack"]
    subprocess.run([*tool, str(package), *map(str, members)], check=True, env=env)
    subprocess.run([*tool, "--check", str(package)], check=True, env=env)


def main() -> int:
    if len(sys.argv) != 2:
        fail("usage: build.py <newmota checkout>")
    newmota = Path(sys.argv[1]).resolve()
    features = known_features(newmota)
    shutil.rmtree(DIST, ignore_errors=True)
    DIST.mkdir()
    index = []
    for folder in sorted(path for path in EXT.iterdir() if path.is_dir()):
        manifest, requires = read_main(folder, features)
        files = [path for path in folder.iterdir() if path.is_file() and path.name != "README.md"]
        if len(files) == 1:
            output = DIST / f"{folder.name}.be"
            shutil.copyfile(files[0], output)
        else:
            output = DIST / f"{folder.name}.next"
            pack(newmota, folder, output)
        data = output.read_bytes()
        index.append(
            {
                "id": manifest["id"],
                "version": manifest["version"],
                "file": output.name,
                "requires": requires,
                "size": len(data),
                "sha256": hashlib.sha256(data).hexdigest(),
            }
        )
        print(f"{output.name}: {len(data)} bytes")
    (DIST / "index.json").write_text(json.dumps(index, indent=1) + "\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
