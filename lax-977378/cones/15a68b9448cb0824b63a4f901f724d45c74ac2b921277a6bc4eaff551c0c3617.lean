-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.Basic
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic

structure Graph (c : Nat) where
  size : Nat
  edge : Fin size → Fin size → Prop
  symm : ∀ x y, edge x y → edge y x
  loopless : ∀ x, ¬ edge x x
  pred : Fin c → Fin size → Prop

end Lax977378.Logic
end

-- Lax977378.OuterContexts
section
namespace Lax977378.OuterContexts

open Lax977378.Logic

def within {c : Nat} (G : Graph c) : Nat → Fin G.size → Fin G.size → Prop
  | 0, x, y => x = y
  | i+1, x, y => within G i x y ∨ ∃ z, within G i x z ∧ G.edge z y

end Lax977378.OuterContexts
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests
end Lax977378.RecordTests
end

-- Lax977378.CountParameters
section
namespace Lax977378.CountParameters
end Lax977378.CountParameters
end

-- Lax977378.Planting
section
namespace Lax977378.Planting

open Lax977378.Logic Lax977378.OuterContexts Lax977378.RecordTests Lax977378.CountParameters

def ProperOn {c q} (G : Graph c) (p : Nat) (P : Finset (Fin G.size))
    (k : Fin G.size → Fin q) : Prop :=
  ∀ u ∈ P, ∀ v ∈ P, u ≠ v → within G p u v → k u ≠ k v

end Lax977378.Planting
end
