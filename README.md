# lowpoly-unfold

Re-cuts a low poly papercraft template from its folded 3D model (`fold3d.json`, made by [lowpoly-fold](https://github.com/HI-IDN/lowpoly-fold) from a template traced by [lowpoly-trace](https://github.com/HI-IDN/lowpoly-trace)): fewer pieces, no seam shorter than a strip of 15 mm tape, mirror twins kept.

```sh
make install                                   # pip install -e .; pulls lowpoly-trace from GitHub
make segment CONFIG=data/<m>/<m>.yaml MATERIAL=green     # greedy re-cut with random restarts
make partition CONFIG=data/<m>/<m>.yaml MATERIAL=green   # exact, set partitioning (HiGHS or Gurobi)
make evolve CONFIG=data/<m>/<m>.yaml MATERIAL=green      # evolutionary search
lowpoly-unfold                                 # one command, one subcommand per stage
```

Docs: <https://hi-idn.github.io/lowpoly-unfold/> (built from `docs/`). This is a research prototype for a follow-up paper.

This repository was split out of `lowpoly-pdf2svg` (December 2026), with its git history.

## Licence

Code: [MIT](LICENSE). Docs and the test fixture (a fold of lowpoly-trace's synthetic example): [CC BY 4.0](LICENSE-docs).

## Credit

Developed on the Bowser papercraft mask by Remy Del Toro (© 2017), free for personal use; this repository does not include the template.
