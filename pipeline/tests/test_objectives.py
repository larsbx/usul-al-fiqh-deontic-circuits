"""Every source an objective or an order cites in Lean is a registered, pinned witness."""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LEAN = ROOT / "formal/lean"
SOURCED = re.compile(r'\.sourced\s+"([^"]+)"')
REF = re.compile(r"src:([a-z0-9-]+)/v\d{2}:p\d{3}")


def _cited() -> dict[str, set[str]]:
    """The non-empty loci cited by each module that uses `Usul.Objectives` (blank ones are refusal vectors)."""
    files = [p for p in LEAN.rglob("*.lean") if ".lake" not in p.relative_to(LEAN).parts]
    texts = {p.relative_to(LEAN).as_posix(): p.read_text(encoding="utf-8") for p in files}
    return {name: set(SOURCED.findall(t)) for name, t in texts.items()
            if name == "Usul/Objectives.lean" or "import Usul.Objectives\n" in t}


def test_cited_loci_name_pinned_witnesses():
    registry = (ROOT / "corpus/registry.json").read_text(encoding="utf-8")
    pinned = json.loads((ROOT / "corpus/lock.json").read_text(encoding="utf-8"))["witnesses"]
    cited = _cited()
    assert cited["Usul/Objectives.lean"]
    for name, loci in cited.items():
        for locus in loci:
            m = REF.fullmatch(locus)
            assert m, f"{name}: {locus} is not a page locus"
            assert m[1] in pinned and f'"id": "{m[1]}"' in registry, f"{name}: {m[1]} is not registered and pinned"
