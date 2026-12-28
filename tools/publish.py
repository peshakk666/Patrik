"""Generate beside the published directory and restore the old map on swap failure."""

import shutil
import tempfile
from pathlib import Path

from .export import build


def publish(cfg, area, out, only):
    out.parent.mkdir(parents=True, exist_ok=True)
    lock = out.parent / ("." + out.name + ".lock")
    with lock.open("x") as f:
        f.write("generation")
    try:
        with tempfile.TemporaryDirectory(dir=out.parent, prefix=".map-") as temp:
            staging = Path(temp) / "next"
            previous = Path(temp) / "previous"
            if out.exists():
                shutil.copytree(out, staging)
            report = build(cfg, area, staging, only)
            if out.exists():
                out.rename(previous)
            try:
                staging.rename(out)
            except OSError:
                if previous.exists():
                    previous.rename(out)
                raise
            return report
    finally:
        lock.unlink()
