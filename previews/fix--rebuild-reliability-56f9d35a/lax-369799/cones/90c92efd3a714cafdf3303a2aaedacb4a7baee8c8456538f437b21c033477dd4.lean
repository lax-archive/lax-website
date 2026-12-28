-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic
import Mathlib.Order.FixedPoints

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems
end Lax369799.TransitionSystems
end

-- Lax369799.ModalMuCalculus
section
namespace Lax369799.ModalMuCalculus

open TransitionSystems

inductive Formula (P : Type) : ℕ → Type
  | top {n} : Formula P n
  | bot {n} : Formula P n
  | proposition {n} : P → Formula P n
  | negProposition {n} : P → Formula P n
  | variable {n} : Fin n → Formula P n
  | conj {n} : Formula P n → Formula P n → Formula P n
  | disj {n} : Formula P n → Formula P n → Formula P n
  | diamond {n} : Formula P n → Formula P n
  | box {n} : Formula P n → Formula P n
  | mu {n} : Formula P (n + 1) → Formula P n
  | nu {n} : Formula P (n + 1) → Formula P n

end Lax369799.ModalMuCalculus
end

-- Lax369799.UnrestrictedTransitionSystems
section
namespace Lax369799.UnrestrictedTransitionSystems

structure TransitionSystem (P : Type) where
  Vertex : Type
  initial : Vertex
  edge : Vertex → Vertex → Prop
  valuation : Vertex → Set P

end Lax369799.UnrestrictedTransitionSystems
end

-- Lax369799.UnrestrictedLogic
section
namespace Lax369799.UnrestrictedLogic

open UnrestrictedTransitionSystems

def muEval {P : Type} (S : TransitionSystem P) :
    {n : ℕ} → ModalMuCalculus.Formula P n → (Fin n → Set S.Vertex) → Set S.Vertex
  | _, .top, _ => Set.univ
  | _, .bot, _ => ∅
  | _, .proposition p, _ => {v | p ∈ S.valuation v}
  | _, .negProposition p, _ => {v | p ∉ S.valuation v}
  | _, .variable i, ρ => ρ i
  | _, .conj φ ψ, ρ => muEval S φ ρ ∩ muEval S ψ ρ
  | _, .disj φ ψ, ρ => muEval S φ ρ ∪ muEval S ψ ρ
  | _, .diamond φ, ρ => {v | ∃ w, S.edge v w ∧ w ∈ muEval S φ ρ}
  | _, .box φ, ρ => {v | ∀ w, S.edge v w → w ∈ muEval S φ ρ}
  | _, .mu φ, ρ => sInf {X | muEval S φ (Fin.cases X ρ) ⊆ X}
  | _, .nu φ, ρ => sSup {X | X ⊆ muEval S φ (Fin.cases X ρ)}

end Lax369799.UnrestrictedLogic
end

-- Lax369799.FiniteModelChecking
section
namespace Lax369799.FiniteModelChecking

abbrev Graph (P : Type) (k : ℕ) :=
  Fin (k+1) × (Fin (k+1) → Fin (k+1) → Bool) × (Fin (k+1) → P → Bool)

def semantics {P : Type} {k : ℕ} (G : Graph P k) : UnrestrictedTransitionSystems.TransitionSystem P :=
  ⟨Fin (k+1),G.1,(fun v w => G.2.1 v w = true),(fun v => {p | G.2.2 v p = true})⟩

def muCheck {P : Type} {k : ℕ} (G : Graph P k) :
    {n : ℕ} → ModalMuCalculus.Formula P n → (Fin n → Fin (k+1) → Bool) → Fin (k+1) → Bool
  | _, .top, _, _ => true
  | _, .bot, _, _ => false
  | _, .proposition p, _, v => G.2.2 v p
  | _, .negProposition p, _, v => !(G.2.2 v p)
  | _, .variable i, ρ, v => ρ i v
  | _, .conj φ ψ, ρ, v => muCheck G φ ρ v && muCheck G ψ ρ v
  | _, .disj φ ψ, ρ, v => muCheck G φ ρ v || muCheck G ψ ρ v
  | _, .diamond φ, ρ, v => decide (∃ w,G.2.1 v w = true ∧ muCheck G φ ρ w = true)
  | _, .box φ, ρ, v => decide (∀ w,G.2.1 v w = true → muCheck G φ ρ w = true)
  | _, .mu φ, ρ, v => decide (∀ X : Fin (k+1) → Bool,
      (∀ w,muCheck G φ (Fin.cases X ρ) w = true → X w = true) → X v = true)
  | _, .nu φ, ρ, v => decide (∃ X : Fin (k+1) → Bool,
      X v = true ∧ ∀ w,X w = true → muCheck G φ (Fin.cases X ρ) w = true)

axiom mu_correct {P : Type} {k n : ℕ} (G : Graph P k)
    (φ : ModalMuCalculus.Formula P n) (ρ : Fin n → Fin (k+1) → Bool) (v : Fin (k+1)) :
    muCheck G φ ρ v = true ↔ v ∈ UnrestrictedLogic.muEval (semantics G) φ (fun i => {w | ρ i w = true})

end Lax369799.FiniteModelChecking
end
