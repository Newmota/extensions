"""Run every script in tests/ in a host Berry with Newmota's native pixmat.

    python3 tools/test.py <newmota checkout>

The interpreter is built from the checkout in a temporary directory on every run, so it always
matches the checkout. CC and CXX select the compilers.
"""

from __future__ import annotations

import os
import shlex
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HOST = ROOT / "tools/host"


def build(newmota: Path, work: Path) -> Path:
    berry = newmota / "src/third_party/berry"
    app = newmota / "src/app"
    generated = work / "generated"
    generated.mkdir()
    # Berry's constant tables, as in Newmota's tools/newmota/berry.py.
    config = [str(berry / "default" / name) for name in ("berry_conf.h", "newmota_conf.h")]
    coc = [sys.executable, str(berry / "tools/coc/coc")]
    subprocess.run(
        [*coc, "-o", str(generated), str(berry / "src"), "-c", *config],
        check=True,
        stdout=subprocess.DEVNULL,
    )
    sources = [
        *sorted(path for path in (berry / "src").glob("*.c") if path.name != "be_repl.c"),
        app / "support/float_math.cpp",
        app / "services/berry/modules/pixmat/pixmat_module.cpp",
        HOST / "port.c",
        HOST / "main.cpp",
    ]
    cc = shlex.split(os.environ.get("CC", "cc"))
    cxx = shlex.split(os.environ.get("CXX", "c++"))
    # be_bytecode.c fills a bvalue pointer through bproto**, which strict aliasing does not allow.
    flags = ["-O2", "-w", "-fno-strict-aliasing", "-DNEWMOTA=1"]
    flags += [f"-I{path}" for path in (berry / "src", generated, app, app / "include")]

    def compile_source(source: Path) -> Path:
        output = work / f"{source.stem}.o"
        compiler = cc if source.suffix == ".c" else [*cxx, "-std=c++17"]
        subprocess.run([*compiler, *flags, "-c", str(source), "-o", str(output)], check=True)
        return output

    with ThreadPoolExecutor(os.cpu_count()) as pool:
        objects = list(pool.map(compile_source, sources))
    binary = work / "berry"
    subprocess.run([*cxx, *map(str, objects), "-lm", "-o", str(binary)], check=True)
    return binary


def main() -> int:
    if len(sys.argv) != 2:
        sys.exit("error: usage: test.py <newmota checkout>")
    newmota = Path(sys.argv[1]).resolve()
    with tempfile.TemporaryDirectory() as work:
        try:
            binary = build(newmota, Path(work))
        except subprocess.CalledProcessError as error:
            sys.exit(f"error: building the host Berry failed: {shlex.join(error.cmd)}")
        failed = False
        for script in sorted((ROOT / "tests").glob("*.be")):
            name = script.relative_to(ROOT)
            # Scripts open ext/ relative to the repository root.
            passed = subprocess.run([str(binary), str(name)], cwd=ROOT).returncode == 0
            print(f"{name}: {'passed' if passed else 'FAILED'}", flush=True)
            failed |= not passed
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
