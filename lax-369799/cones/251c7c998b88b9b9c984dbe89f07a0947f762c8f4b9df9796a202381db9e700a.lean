-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.WithOne.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.Monotone.Basic
import Mathlib.SetTheory.Cardinal.Finite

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
end Lax369799.FinitePresentations
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.UnaryFactorization
section
namespace Lax369799.UnaryFactorization
end Lax369799.UnaryFactorization
end

-- Lax369799.SetSystemAlgebras
section
namespace Lax369799.SetSystemAlgebras
end Lax369799.SetSystemAlgebras
end

-- Lax369799.UnaryGraphEvaluation
section
namespace Lax369799.UnaryGraphEvaluation

open RankedSystems (RankedSet Presentation)

open FinitePresentations FiniteSyntacticAlgebra UnaryFactorization SetSystemAlgebras

def graph {A : RankedSet} {V : Type} (next : V → V) (start : V) (b : V → A 1) :
    Presentation A 0 V where
  label := fun v => ⟨1, b v⟩
  initial := {start}
  root := ∅
  edge := fun v d t => d = 0 ∧ t = .inl (next v)
  direction_valid := by rintro v d t ⟨rfl, _⟩; exact Nat.zero_lt_one

end Lax369799.UnaryGraphEvaluation
end
