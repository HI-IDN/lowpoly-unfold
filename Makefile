# Rework a folded papercraft model (fold3d.json from lowpoly-trace's `make -f fold3d.mk`) into a better template.
#   make export     lowpoly-trace's export with generated glue tabs (YAML `tabs:`) and pieces numbered in build order
#   make flaps      add the YAML's `tabs: extra_flaps:` to an export that is already cut
#   make assembly   build order: data/<project>/assembly.json (the viewer's Assemble player) and assembly.csv
#   make headfit    fit the folded mask to a head (YAML `fit:`, HEAD=child|female|male overrides it):
#                   head-fit.json, head-fit-views.svg and head-fit-eyes.svg (A4, sight holes at 1:1); COMPARE=1 prints every preset
#   make segment PIECES=piece-11-04,piece-11-05  (or MATERIAL=green) re-cut those pieces and their
#                   twins from the 3D mesh: fewer pieces, no seam shorter than a 15 mm tape strip,
#                   mirror twins kept; CSVs, flat SVG and a 3D preview in data/<project>/segment/
#   make partition MATERIAL=green  the same, solved exactly over a pool of candidate pieces
#                   (set partitioning; SOLVER=gurobi uses Gurobi, default HiGHS from SciPy)
#   make evolve MATERIAL=green  evolutionary search over re-cuts, scored by seams and sheets
#   make check      the tests (a re-cut of the synthetic example)
#   make install    pip install -e . (pulls lowpoly-trace from GitHub)

PYTHON  ?= python3
PATHSEP := $(if $(filter Windows_NT,$(OS)),;,:)
# lowpoly-trace: installed, or a clone next to this one (TRACE=path) put on the path too.
TRACE   ?= ../lowpoly-trace
export PYTHONPATH := $(CURDIR)/src$(if $(wildcard $(TRACE)/src),$(PATHSEP)$(abspath $(TRACE))/src)$(if $(PYTHONPATH),$(PATHSEP)$(PYTHONPATH))
CONFIG  ?= data/example/example.yaml
OUT     ?= $(patsubst %/,%,$(dir $(CONFIG)))
FOLD3D  ?= $(OUT)/fold3d.json
SEGMENT ?= $(if $(MATERIAL),$(MATERIAL),segment)
PICK     = $(if $(PIECES),--pieces $(PIECES),) $(if $(MATERIAL),--material $(MATERIAL),)

.PHONY: export flaps assembly headfit segment partition evolve check install
export:
	$(PYTHON) -m lowpoly_unfold.export --config $(CONFIG) --output $(OUT)

flaps:
	$(PYTHON) -m lowpoly_unfold.retab --config $(CONFIG)

assembly:
	@test -f $(FOLD3D) || { echo "$(FOLD3D) not found: fold the model with lowpoly-trace's make -f fold3d.mk first"; exit 2; }
	$(PYTHON) -m lowpoly_unfold.assembly --fold3d $(FOLD3D)

headfit:   # no rebuild: uses the fold3d.json there is
	$(PYTHON) -m lowpoly_unfold.headfit --config $(CONFIG) $(if $(HEAD),--head $(HEAD),) $(if $(filter 1,$(COMPARE)),--compare,)

segment:
	@test -f $(FOLD3D) || { echo "$(FOLD3D) not found: fold the model with lowpoly-trace's make -f fold3d.mk first"; exit 2; }
	$(PYTHON) -m lowpoly_unfold.segment --fold3d $(FOLD3D) --name $(SEGMENT) $(PICK) $(if $(RESTARTS),--restarts $(RESTARTS),)

partition:
	@test -f $(FOLD3D) || { echo "$(FOLD3D) not found: fold the model with lowpoly-trace's make -f fold3d.mk first"; exit 2; }
	$(PYTHON) -m lowpoly_unfold.partition --fold3d $(FOLD3D) --name $(SEGMENT)-partition $(PICK) \
	  $(if $(RESTARTS),--restarts $(RESTARTS),) $(if $(SOLVER),--solver $(SOLVER),)

evolve:
	@test -f $(FOLD3D) || { echo "$(FOLD3D) not found: fold the model with lowpoly-trace's make -f fold3d.mk first"; exit 2; }
	$(PYTHON) -m lowpoly_unfold.evolve --fold3d $(FOLD3D) $(PICK)

check:
	$(PYTHON) -m pytest -q

install:   # lowpoly-trace from a clone at TRACE if there is one, else from GitHub (not on PyPI yet)
	$(PYTHON) -m pip install $(if $(wildcard $(TRACE)/pyproject.toml),-e $(TRACE),"lowpoly-trace @ git+https://github.com/HI-IDN/lowpoly-trace") -e .
