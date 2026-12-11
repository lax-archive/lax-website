-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

structure Presentation (A : RankedSet) (n : ℕ) (V : Type) where
  label : V → Symbol A
  initial : Set V
  root : Set V
  edge : V → ℕ → V ⊕ Fin n → Prop
  direction_valid : ∀ v d t, edge v d t → d < (label v).1

end Lax369799.RankedSystems
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations

open RankedSystems

structure FiniteSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)

end Lax369799.FinitePresentations
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.UnaryComposition
section
namespace Lax369799.UnaryComposition

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def application {A : RankedSet} {n : ℕ} (b : A 1) (a : A n) : FiniteSystem A n where
  size := 2
  graph := {
    label := Fin.cases ⟨1, b⟩ (fun _ => ⟨n, a⟩)
    initial := {0}
    root := ∅
    edge := fun v d t =>
      (v = 0 ∧ d = 0 ∧ t = .inl 1) ∨
      (v = 1 ∧ ∃ j : Fin n, d = j.val ∧ t = .inr j)
    direction_valid := by
      rintro v d t (⟨rfl, rfl, _⟩ | ⟨rfl, j, rfl, _⟩)
      · exact Nat.zero_lt_one
      · exact j.isLt }

end Lax369799.UnaryComposition
end
