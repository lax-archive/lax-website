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

inductive Walk (G : Graph) : Fin G.vertices → Fin G.vertices → ℤ → Prop
  | nil (v : Fin G.vertices) : Walk G v v 0
  | cons {u v z : Fin G.vertices} {a b : ℤ}
      (edge : G.edge u v = some a) (tail : Walk G v z b) : Walk G u z (a + b)

def NoNegativeCycle (G : Graph) : Prop :=
  ∀ v d, Walk G v v d → 0 ≤ d

def Distance (G : Graph) (u v : Fin G.vertices) : Option ℤ → Prop
  | none => ¬ ∃ d, Walk G u v d
  | some d => Walk G u v d ∧ ∀ d', Walk G u v d' → d ≤ d'

end Lax489179.WeightedAPSP
end

-- Lax489179.DistanceProperties
section
namespace Lax489179.DistanceProperties

open WeightedAPSP

axiom diagonal_zero (G : Graph) (h : NoNegativeCycle G) (v : Fin G.vertices) :
    Distance G v v (some 0)

end Lax489179.DistanceProperties
end
