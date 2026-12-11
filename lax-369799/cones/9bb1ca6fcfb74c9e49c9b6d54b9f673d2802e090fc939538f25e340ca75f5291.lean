-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems
end Lax369799.RankedSystems
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata

open RankedSystems Morphisms Algebras

structure WordCondition (unary nullary : ℕ) where
  states : ℕ
  initial : Fin states
  step : Fin states → (Fin unary ⊕ Fin nullary) → Fin states
  priority : Fin states → ℕ
  final : Set (Fin states)

def WordCondition.AcceptsFinite {u z : ℕ} (D : WordCondition u z)
    (w : List (Fin u)) (a : Fin z) : Prop :=
  D.step (w.foldl (fun q b => D.step q (.inl b)) D.initial) (.inr a) ∈ D.final

end Lax369799.UnfoldAutomata
end
