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

-- Lax369799.RankedSystems
section
namespace Lax369799
end Lax369799

namespace Lax369799.RankedSystems
end Lax369799.RankedSystems

namespace Lax369799.RankedSystems.Presentation
end Lax369799.RankedSystems.Presentation

namespace Lax369799.RankedSystems.SetSystem
end Lax369799.RankedSystems.SetSystem

namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems
end Lax369799.TransitionSystems

namespace Lax369799.TransitionSystems.TransitionSystem
end Lax369799.TransitionSystems.TransitionSystem
end

-- Lax369799.ModalMuCalculus
section
namespace Lax369799.ModalMuCalculus.Formula.eval
end Lax369799.ModalMuCalculus.Formula.eval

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

abbrev Sentence (P : Type) := Formula P 0

end Lax369799.ModalMuCalculus
end

-- Lax369799.MonadicSecondOrder
section
namespace Lax369799.MonadicSecondOrder
end Lax369799.MonadicSecondOrder

namespace Lax369799.MonadicSecondOrder.Formula
end Lax369799.MonadicSecondOrder.Formula

namespace Lax369799.MonadicSecondOrder.Formula.disj
end Lax369799.MonadicSecondOrder.Formula.disj

namespace Lax369799.MonadicSecondOrder.Formula.edge
end Lax369799.MonadicSecondOrder.Formula.edge

namespace Lax369799.MonadicSecondOrder.Formula.equal
end Lax369799.MonadicSecondOrder.Formula.equal

namespace Lax369799.MonadicSecondOrder.Formula.eval
end Lax369799.MonadicSecondOrder.Formula.eval

namespace Lax369799.MonadicSecondOrder.Formula.existsSet
end Lax369799.MonadicSecondOrder.Formula.existsSet

namespace Lax369799.MonadicSecondOrder.Formula.existsVertex
end Lax369799.MonadicSecondOrder.Formula.existsVertex

namespace Lax369799.MonadicSecondOrder.Formula.initial
end Lax369799.MonadicSecondOrder.Formula.initial

namespace Lax369799.MonadicSecondOrder.Formula.member
end Lax369799.MonadicSecondOrder.Formula.member

namespace Lax369799.MonadicSecondOrder.Formula.neg
end Lax369799.MonadicSecondOrder.Formula.neg

namespace Lax369799.MonadicSecondOrder.Formula.proposition
end Lax369799.MonadicSecondOrder.Formula.proposition
end

-- Lax369799.UnrestrictedTransitionSystems
section
namespace Lax369799.UnrestrictedTransitionSystems
end Lax369799.UnrestrictedTransitionSystems

namespace Lax369799.UnrestrictedTransitionSystems.TransitionSystem
end Lax369799.UnrestrictedTransitionSystems.TransitionSystem
end

-- Lax369799.UnrestrictedLogic
section
namespace Lax369799.UnrestrictedLogic
end Lax369799.UnrestrictedLogic

namespace Lax369799.UnrestrictedLogic.msoEval
end Lax369799.UnrestrictedLogic.msoEval

namespace Lax369799.UnrestrictedLogic.muEval
end Lax369799.UnrestrictedLogic.muEval

namespace Lax369799.UnrestrictedLogic.translate
end Lax369799.UnrestrictedLogic.translate
end

-- Lax369799.FiniteModelChecking
section
namespace Lax369799.FiniteModelChecking.msoCheck
end Lax369799.FiniteModelChecking.msoCheck

namespace Lax369799.FiniteModelChecking

abbrev Graph (P : Type) (k : ℕ) :=
  Fin (k+1) × (Fin (k+1) → Fin (k+1) → Bool) × (Fin (k+1) → P → Bool)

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

def mu {P : Type} {k : ℕ} (G : Graph P k) (φ : ModalMuCalculus.Sentence P) : Bool :=
  muCheck G φ Fin.elim0 G.1

end Lax369799.FiniteModelChecking
end
