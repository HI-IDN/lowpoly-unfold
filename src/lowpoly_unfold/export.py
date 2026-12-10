"""lowpoly-trace's export with this package's extras: generated glue tabs (retab.py; the YAML's
`tabs:` block, 7.5 mm by default, mirrored between twins, never across a fold, flaps at stress
points) and piece numbers in build order from the folded model (assembly.py).

lowpoly-trace's own `export` picks these up by itself when this package is installed;
`python -m lowpoly_unfold.export` (same options) runs them explicitly.
"""

from __future__ import annotations

from pathlib import Path

from lowpoly_trace.export import ExportHooks
from lowpoly_trace.export import main as trace_export

from .assembly import AssemblyOrder
from .retab import Retabber, TabStyle


class UnfoldExportHooks(ExportHooks):
    def retabber(self, raw: dict, folder: Path):
        style = TabStyle.from_config(raw.get("tabs"))
        return Retabber(style, folder / "mirror-mismatches.csv", folder / "fold3d.json") if style else None

    def build_order(self, folder: Path) -> list[str]:
        fold3d = folder / "fold3d.json"
        return AssemblyOrder(fold3d).order() if fold3d.is_file() else []


def main() -> int:
    return trace_export(UnfoldExportHooks())


if __name__ == "__main__":
    raise SystemExit(main())
