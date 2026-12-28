-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems
end Lax369799.TransitionSystems
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding

open RankedSystems Morphisms TransitionSystems

abbrev TransitionAlphabet (P : Type) : RankedSet := fun _ => Set P

end Lax369799.TransitionEncoding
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

structure UnfoldAutomaton (A : RankedSet) where
  unary : ℕ
  nullary : ℕ
  transition : ∀ n, A (n + 1) → Set (Fin (n + 1) → Fin unary)
  leafTransition : A 0 → Set (Fin nullary)
  condition : WordCondition unary nullary

end Lax369799.UnfoldAutomata
end

-- Lax369799.BisimAutomata
section
namespace Lax369799.BisimAutomata

open RankedSystems Algebras UnfoldAutomata TransitionEncoding

def Duplicate {H : Type} {n m : ℕ} (b : Fin n → H) : Fin (n * m) → H :=
  fun i => b i.divNat

def IsBisimAutomaton {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) : Prop :=
  ∀ (ν : Set P) (n : ℕ) (b : Fin (n + 1) → Fin M.unary),
    b ∈ M.transition n ν → ∀ m, 0 < m →
      ∃ (k : ℕ) (h : (n + 1) * m = k + 1),
        (fun i => Duplicate b (Fin.cast h.symm i)) ∈ M.transition k ν

end Lax369799.BisimAutomata
end

-- Lax369799.SetSystemAlgebras
section
namespace Lax369799.SetSystemAlgebras
end Lax369799.SetSystemAlgebras
end

-- Lax369799.CloneTransitions
section
namespace Lax369799.CloneTransitions

open RankedSystems (RankedSet)

open SetSystemAlgebras BisimAutomata UnfoldAutomata TransitionEncoding

def Closure {H : Type} (B : ∀ n, Set (Fin n → H)) (n : ℕ) : Set (Fin n → H) :=
  {b | ∃ p m, 0 < p ∧ 0 < m ∧ ∃ h : p * m = n,
    ∃ c ∈ B p, b = fun i => Duplicate c (Fin.cast h.symm i)}

noncomputable def automaton {P H : Type} [Fintype H] {z : ℕ}
    (B : Set P → ∀ n, Set (Fin n → H)) (leaves : Set P → Set (Fin z))
    (D : WordCondition (Fintype.card H) z) : UnfoldAutomaton (TransitionAlphabet P) where
  unary := Fintype.card H
  nullary := z
  transition := fun n ν => {b | (fun i => (Fintype.equivFin H).symm (b i)) ∈ Closure (B ν) (n + 1)}
  leafTransition := leaves
  condition := D

axiom clone_automaton {P H : Type} [Fintype H] {z : ℕ}
    (B : Set P → ∀ n, Set (Fin n → H)) (leaves : Set P → Set (Fin z))
    (D : WordCondition (Fintype.card H) z) : IsBisimAutomaton (automaton B leaves D)

end Lax369799.CloneTransitions
end
