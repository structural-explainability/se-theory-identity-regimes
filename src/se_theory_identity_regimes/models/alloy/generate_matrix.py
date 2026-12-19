# generate_matrix.py
#
# Generates the matrix block of discriminating_transformations.als from the
# Lean source (SE/IdentityRegimes/Transform/Core.lean), so the Alloy data cannot
# drift by hand-copying. Run from the repository root:
#
#   uv run python src/se_theory_identity_regimes/models/alloy/generate_matrix.py
import re
from pathlib import Path

src = Path("SE/IdentityRegimes/Transform/Core.lean").read_text(encoding="utf-8")

rows: dict[str, dict[str, str]] = {}
for name, body in re.findall(
    r"private def (\w+)Row : Transformation → ClassificationValue\n(.*?)(?=\n\S|\n\n)",
    src,
    re.DOTALL,
):
    rows[name] = dict(re.findall(r"\|\s*\.(\w+)\s*=>\s*\.(\w+)", body))

regime_of = {
    row: regime
    for regime, row in re.findall(r"\|\s*\.(\w+),\s*t\s*=>\s*(\w+)Row\s+t", src)
}
assert len(rows) == 9 and len(regime_of) == 9, (len(rows), len(regime_of))
columns = list(next(iter(rows.values())))
assert len(columns) == 10 and all(list(r) == columns for r in rows.values())

value = {"prs": "Prs", "brk": "Brk", "ign": "Ign"}
out = [
    "-- === Matrix data, generated from SE/IdentityRegimes/Transform/Core.lean ===",
    "",
    "abstract sig Value {}",
    "one sig Prs, Brk, Ign extends Value {}",
    "",
    "abstract sig Trans {}",
    "one sig " + ", ".join(columns) + " extends Trans {}",
    "",
    "abstract sig Regime { m: Trans -> one Value }",
    "one sig " + ", ".join(regime_of[r] for r in rows) + " extends Regime {}",
    "",
    "fact matrix {",
]
for row, cells in rows.items():
    out.append(
        f"  {regime_of[row]}.m = "
        + " + ".join(f"{t}->{value[v]}" for t, v in cells.items())
    )
out.append("}")
print("\n".join(out))
