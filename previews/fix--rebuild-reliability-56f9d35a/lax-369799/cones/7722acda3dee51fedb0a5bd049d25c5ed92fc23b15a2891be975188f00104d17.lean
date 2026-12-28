-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations
end Lax369799.FinitePresentations
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.FiniteBranchWords
section
namespace Lax369799.FiniteBranchWords

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

abbrev State (Z : Type) := Option ((Z → Z) ⊕ Z)

def machine {U Z : Type} (f : U → Z → Z) (F : Set Z) : DFA (U ⊕ Z) (State Z) where
  start := some (.inl id)
  step := fun s c => match s, c with
    | some (.inl g), .inl b => some (.inl (g ∘ f b))
    | some (.inl g), .inr a => some (.inr (g a))
    | _, _ => none
  accept := {s | ∃ a ∈ F, s = some (.inr a)}

end Lax369799.FiniteBranchWords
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

-- Lax369799.CombinedWordCondition
section
namespace Lax369799.CombinedWordCondition

open UnfoldAutomata FiniteBranchWords

noncomputable def combine {u z : ℕ} (D : WordCondition u z)
    (f : Fin u → Fin z → Fin z) (F : Set (Fin z)) : WordCondition u z := by
  classical
  let Q := Fin D.states × State (Fin z)
  let e := Fintype.equivFin Q
  exact {
    states := Fintype.card Q
    initial := e (D.initial, (machine f F).start)
    step := fun q a => e (D.step (e.symm q).1 a, (machine f F).step (e.symm q).2 a)
    priority := fun q => D.priority (e.symm q).1
    final := {q | (e.symm q).2 ∈ (machine f F).accept} }

axiom finite_iff {u z : ℕ} (D : WordCondition u z)
    (f : Fin u → Fin z → Fin z) (F : Set (Fin z))
    (w : List (Fin u)) (a : Fin z) :
    (combine D f F).AcceptsFinite w a ↔ w.foldr f a ∈ F

end Lax369799.CombinedWordCondition
end
