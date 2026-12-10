"""Re-cut the synthetic example (lowpoly-trace's data/example, folded by its make -f fold3d.mk) end to end."""
import subprocess
import sys
from pathlib import Path

FOLD3D = Path(__file__).parent / "fixtures" / "example-fold3d.json"


def run(module: str, out: Path, *extra: str) -> None:
    subprocess.run([sys.executable, "-m", f"lowpoly_unfold.{module}", "--fold3d", str(FOLD3D),
                    "--material", "white", "--out", str(out), *extra], check=True)


def test_segment(tmp_path):
    run("segment", tmp_path, "--name", "smoke", "--restarts", "2")
    assert (tmp_path / "smoke-new-pieces.csv").read_text().count("\n") > 1
    assert (tmp_path / "smoke-new.svg").stat().st_size > 0


def test_evolve(tmp_path):
    run("evolve", tmp_path, "--generations", "2", "--population", "4", "--workers", "1")
    assert (tmp_path / "evolve-1-pieces.csv").is_file()
