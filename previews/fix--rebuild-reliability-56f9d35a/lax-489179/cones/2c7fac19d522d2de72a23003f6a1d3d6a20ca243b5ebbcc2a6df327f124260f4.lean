-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.FinRange
import Mathlib.Data.Nat.Log
import Mathlib.SetTheory.Cardinal.Finite

-- Lax489179.WeightedAPSP
section
namespace Lax489179.WeightedAPSP

structure Graph where
  vertices : ℕ
  edge : Fin vertices → Fin vertices → Option ℤ

def BoundedWeights (c : ℕ) (G : Graph) : Prop :=
  ∀ u v z, G.edge u v = some z → z.natAbs ≤ G.vertices ^ c

end Lax489179.WeightedAPSP
end
