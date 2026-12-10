"""One command for every stage: `lowpoly-unfold <stage> [options]`."""

from __future__ import annotations

import importlib
import sys

from . import __version__

# stage name -> (module, one-line description)
STAGES = {
    "export": ("export", "lowpoly-trace's export with generated glue tabs and build-order numbers"),
    "retab": ("retab", "add the YAML's extra flaps to an export that is already cut"),
    "assembly": ("assembly", "build order from the folded model (far from the neck first, twins together)"),
    "headfit": ("headfit", "fit the folded mask to a head mesh, with sight holes"),
    "segment": ("segment", "re-cut pieces from the folded 3D mesh (greedy, randomised restarts)"),
    "partition": ("partition", "exact re-cut by set partitioning (HiGHS, or Gurobi if installed)"),
    "evolve": ("evolve", "evolutionary search over re-cuts, scored by seams and sheets"),
}


def usage() -> str:
    width = max(map(len, STAGES))
    lines = [f"usage: lowpoly-unfold <stage> [options]   (version {__version__})", "", "stages:"]
    lines += [f"  {name:<{width}}  {text}" for name, (_, text) in STAGES.items()]
    lines += ["", "lowpoly-unfold <stage> --help shows the options of one stage."]
    return "\n".join(lines)


def main(argv: list[str] | None = None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    if not argv or argv[0] in ("-h", "--help"):
        print(usage())
        return 0
    if argv[0] == "--version":
        print(__version__)
        return 0
    stage, rest = argv[0], argv[1:]
    if stage not in STAGES:
        print(f"unknown stage: {stage}\n\n{usage()}", file=sys.stderr)
        return 2
    module = importlib.import_module(f".{STAGES[stage][0]}", __package__)
    sys.argv = [f"lowpoly-unfold {stage}", *rest]
    return module.main() or 0


if __name__ == "__main__":
    raise SystemExit(main())
