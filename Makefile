# Re-cut a papercraft template from its folded 3D model (fold3d.json from lowpoly-fold).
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

.PHONY: segment partition evolve check install
segment:
	@test -f $(FOLD3D) || { echo "$(FOLD3D) not found: fold the model with lowpoly-fold first"; exit 2; }
	$(PYTHON) -m lowpoly_unfold.segment --fold3d $(FOLD3D) --name $(SEGMENT) $(PICK) $(if $(RESTARTS),--restarts $(RESTARTS),)

partition:
	@test -f $(FOLD3D) || { echo "$(FOLD3D) not found: fold the model with lowpoly-fold first"; exit 2; }
	$(PYTHON) -m lowpoly_unfold.partition --fold3d $(FOLD3D) --name $(SEGMENT)-partition $(PICK) \
	  $(if $(RESTARTS),--restarts $(RESTARTS),) $(if $(SOLVER),--solver $(SOLVER),)

evolve:
	@test -f $(FOLD3D) || { echo "$(FOLD3D) not found: fold the model with lowpoly-fold first"; exit 2; }
	$(PYTHON) -m lowpoly_unfold.evolve --fold3d $(FOLD3D) $(PICK)

check:
	$(PYTHON) -m pytest -q

install:   # lowpoly-trace from a clone at TRACE if there is one, else from GitHub (not on PyPI yet)
	$(PYTHON) -m pip install $(if $(wildcard $(TRACE)/pyproject.toml),-e $(TRACE),"lowpoly-trace @ git+https://github.com/HI-IDN/lowpoly-trace") -e .
