-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.VertexCover
import Mathlib.Data.Finset.BooleanAlgebra
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Tactic.DeriveFintype

-- Lax906450.StrongNemhauserTrotter
section
namespace Lax906450.StrongNemhauserTrotter

/-- Output labels in vertex order. -/
def labels {n : ℕ} (Z O : Finset (Fin n)) : List ℕ :=
  List.ofFn fun v => if v ∈ Z then 0 else if v ∈ O then 2 else 1

end Lax906450.StrongNemhauserTrotter
end
