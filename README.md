# lowpoly-unfold

Reworks a folded low poly papercraft model into a better template. Input is a template traced by [lowpoly-trace](https://github.com/HI-IDN/lowpoly-trace) and folded by [lowpoly-fold](https://github.com/HI-IDN/lowpoly-fold) (`<model>.svg`, `fold3d.json`). It adds:

- **generated glue tabs**: 7.5 mm by default (half a 15 mm tape strip), mirrored between twins, never across a fold, flaps at stress points (`make export`, the YAML's `tabs:`);
- **build order**: far from the neck first, twins together (`make assembly`); the export numbers pieces in this order;
- **head fit**: scale a mask to a head and mark the sight holes (`make headfit`);
- **re-cut pieces** from the folded mesh: fewer pieces, no seam shorter than a tape strip, mirror twins kept (`make segment`, `partition`, `evolve`).

With this package installed, lowpoly-trace's own `make export` picks up the generated tabs and build order by itself.

```sh
make install                                   # pip install -e .; lowpoly-trace from TRACE or GitHub
make export CONFIG=data/<m>/<m>.yaml           # export with generated tabs, numbered in build order
make assembly CONFIG=data/<m>/<m>.yaml         # build order (assembly.json, assembly.csv)
make headfit CONFIG=data/<m>/<m>.yaml          # head fit with sight holes
make segment CONFIG=data/<m>/<m>.yaml MATERIAL=green     # greedy re-cut with random restarts
make partition CONFIG=data/<m>/<m>.yaml MATERIAL=green   # exact, set partitioning (HiGHS or Gurobi)
make evolve CONFIG=data/<m>/<m>.yaml MATERIAL=green      # evolutionary search
lowpoly-unfold                                 # one command, one subcommand per stage
```

Docs: <https://hi-idn.github.io/lowpoly-unfold/> (built from `docs/`). This is a research prototype for a follow-up paper.

This repository was split out of `lowpoly-pdf2svg` (December 2026), with its git history.

## Licence

Code: [MIT](LICENSE). The head mesh in `assets/head/` is the MakeHuman base mesh (CC0). Docs and the test fixture (a fold of lowpoly-trace's synthetic example): [CC BY 4.0](LICENSE-docs).

## Credit

Developed on the Bowser papercraft mask by Remy Del Toro (© 2017), free for personal use; this repository does not include the template.
