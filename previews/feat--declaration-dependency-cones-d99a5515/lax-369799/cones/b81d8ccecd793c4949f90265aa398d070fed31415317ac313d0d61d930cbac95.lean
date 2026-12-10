-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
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

structure TransitionSystem (P : Type) where
  size : ℕ
  initial : Fin size
  edge : Fin size → Fin size → Prop
  valuation : Fin size → Set P
  reachable : ∀ v, Relation.ReflTransGen edge initial v

abbrev TransitionSystem.Vertex {P : Type} (S : TransitionSystem P) := Fin S.size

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

def Formula.eval {P : Type} (S : TransitionSystem P) :
    {n : ℕ} → Formula P n → (Fin n → Set S.Vertex) → Set S.Vertex
  | _, .top, _ => Set.univ
  | _, .bot, _ => ∅
  | _, .proposition p, _ => {v | p ∈ S.valuation v}
  | _, .negProposition p, _ => {v | p ∉ S.valuation v}
  | _, .variable x, ρ => ρ x
  | _, .conj φ ψ, ρ => φ.eval S ρ ∩ ψ.eval S ρ
  | _, .disj φ ψ, ρ => φ.eval S ρ ∪ ψ.eval S ρ
  | _, .diamond φ, ρ => {v | ∃ w, S.edge v w ∧ w ∈ φ.eval S ρ}
  | _, .box φ, ρ => {v | ∀ w, S.edge v w → w ∈ φ.eval S ρ}
  | _, .mu φ, ρ => sInf {X | φ.eval S (Fin.cases X ρ) ⊆ X}
  | _, .nu φ, ρ => sSup {X | X ⊆ φ.eval S (Fin.cases X ρ)}

abbrev Sentence (P : Type) := Formula P 0

def Models {P : Type} (S : TransitionSystem P) (φ : Sentence P) : Prop :=
  S.initial ∈ φ.eval S Fin.elim0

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

structure TransitionSystem (P : Type) where
  Vertex : Type
  initial : Vertex
  edge : Vertex → Vertex → Prop
  valuation : Vertex → Set P

def ofFinite {P : Type} (S : TransitionSystems.TransitionSystem P) : TransitionSystem P :=
  ⟨S.Vertex,S.initial,S.edge,S.valuation⟩

end Lax369799.UnrestrictedTransitionSystems
end

-- Lax369799.UnrestrictedLogic
section
namespace Lax369799.UnrestrictedLogic.msoEval
end Lax369799.UnrestrictedLogic.msoEval

namespace Lax369799.UnrestrictedLogic.translate
end Lax369799.UnrestrictedLogic.translate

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

def MuModels {P : Type} (S : TransitionSystem P) (φ : ModalMuCalculus.Sentence P) : Prop :=
  S.initial ∈ muEval S φ Fin.elim0

axiom finite_mu_models {P : Type} (S : TransitionSystems.TransitionSystem P)
    (φ : ModalMuCalculus.Sentence P) : MuModels (ofFinite S) φ ↔ ModalMuCalculus.Models S φ

end Lax369799.UnrestrictedLogic
end
