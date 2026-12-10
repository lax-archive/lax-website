-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Encodable.Pi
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

-- Lax369799.MuSubstitution
section
namespace Lax369799.MuSubstitution
end Lax369799.MuSubstitution

namespace Lax369799.MuSubstitution.rename
end Lax369799.MuSubstitution.rename
end

-- Lax369799.FiniteMuEquations
section
namespace Lax369799.FiniteMuEquations
end Lax369799.FiniteMuEquations

namespace Lax369799.FiniteMuEquations.Binder
end Lax369799.FiniteMuEquations.Binder

namespace Lax369799.FiniteMuEquations.bind
end Lax369799.FiniteMuEquations.bind

namespace Lax369799.FiniteMuEquations.solve
end Lax369799.FiniteMuEquations.solve

namespace Lax369799.FiniteMuEquations.value
end Lax369799.FiniteMuEquations.value

namespace Lax369799.FiniteMuEquations.Binder.greatest
end Lax369799.FiniteMuEquations.Binder.greatest

namespace Lax369799.FiniteMuEquations.Binder.least
end Lax369799.FiniteMuEquations.Binder.least
end

-- Lax369799.FixedPointRetraction
section
namespace Lax369799
end Lax369799

namespace Lax369799.FixedPointRetraction
end Lax369799.FixedPointRetraction
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding
end Lax369799.TransitionEncoding
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata
end Lax369799.UnfoldAutomata

namespace Lax369799.UnfoldAutomata.FiniteBranch
end Lax369799.UnfoldAutomata.FiniteBranch

namespace Lax369799.UnfoldAutomata.InfiniteBranch
end Lax369799.UnfoldAutomata.InfiniteBranch

namespace Lax369799.UnfoldAutomata.Labelling
end Lax369799.UnfoldAutomata.Labelling

namespace Lax369799.UnfoldAutomata.Run
end Lax369799.UnfoldAutomata.Run

namespace Lax369799.UnfoldAutomata.UnfoldAutomaton
end Lax369799.UnfoldAutomata.UnfoldAutomaton

namespace Lax369799.UnfoldAutomata.WordCondition
end Lax369799.UnfoldAutomata.WordCondition

namespace Lax369799.UnfoldAutomata.WordCondition.run
end Lax369799.UnfoldAutomata.WordCondition.run
end

-- Lax369799.BisimAutomata
section
namespace Lax369799.BisimAutomata
end Lax369799.BisimAutomata
end

-- Lax369799.ModalTransitions
section
namespace Lax369799.ModalTransitions
end Lax369799.ModalTransitions
end

-- Lax369799.FiniteParityGames
section
namespace Lax369799
end Lax369799

namespace Lax369799.FiniteParityGames
end Lax369799.FiniteParityGames

namespace Lax369799.FiniteParityGames.Game
end Lax369799.FiniteParityGames.Game
end

-- Lax369799.ParityWinningRegions
section
namespace Lax369799.ParityWinningRegions
end Lax369799.ParityWinningRegions
end

-- Lax369799.ParityFixedPoints
section
namespace Lax369799.ParityFixedPoints

open FiniteParityGames ParityWinningRegions

attribute [local instance] Classical.propDecidable

end Lax369799.ParityFixedPoints
end

-- Lax369799.ParityGameEquations
section
namespace Lax369799.ParityGameEquations.solve
end Lax369799.ParityGameEquations.solve

namespace Lax369799.ParityGameEquations

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

end Lax369799.ParityGameEquations
end

-- Lax369799.ModalAcceptanceGame
section
namespace Lax369799.ModalAcceptanceGame
end Lax369799.ModalAcceptanceGame

namespace Lax369799.ModalAcceptanceGame.Edge
end Lax369799.ModalAcceptanceGame.Edge

namespace Lax369799.ModalAcceptanceGame.eve
end Lax369799.ModalAcceptanceGame.eve

namespace Lax369799.ModalAcceptanceGame.priority
end Lax369799.ModalAcceptanceGame.priority

namespace Lax369799.ModalAcceptanceGame.target
end Lax369799.ModalAcceptanceGame.target
end

-- Lax369799.ModalGameEquations
section
namespace Lax369799.ModalGameEquations.boundary
end Lax369799.ModalGameEquations.boundary

namespace Lax369799.ModalGameEquations.lift
end Lax369799.ModalGameEquations.lift

namespace Lax369799.ModalGameEquations.solve
end Lax369799.ModalGameEquations.solve

namespace Lax369799.ModalGameEquations

open TransitionSystems TransitionEncoding UnfoldAutomata ModalTransitions ModalAcceptanceGame

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

end Lax369799.ModalGameEquations
end

-- Lax369799.PriorityCompilation
section
namespace Lax369799.PriorityCompilation
end Lax369799.PriorityCompilation

namespace Lax369799.PriorityCompilation.compile
end Lax369799.PriorityCompilation.compile
end

-- Lax369799.FiniteModalData
section
namespace Lax369799.FiniteModalData

open ModalMuCalculus ModalTransitions UnfoldAutomata

def elements (α : Type) [Fintype α] [Encodable α] : List α :=
  letI : LinearOrder α := LinearOrder.lift' (fun a : α => Encodable.encode a) Encodable.encode_injective
  Finset.univ.sort (· ≤ ·)

open TransitionEncoding TransitionSystems

end Lax369799.FiniteModalData
end

-- Lax369799.MonadicSecondOrder
section
namespace Lax369799.MonadicSecondOrder

open TransitionSystems

inductive Formula (P : Type) : ℕ → ℕ → Type
  | equal {m n} : Fin m → Fin m → Formula P m n
  | initial {m n} : Fin m → Formula P m n
  | proposition {m n} : P → Fin m → Formula P m n
  | edge {m n} : Fin m → Fin m → Formula P m n
  | member {m n} : Fin m → Fin n → Formula P m n
  | neg {m n} : Formula P m n → Formula P m n
  | disj {m n} : Formula P m n → Formula P m n → Formula P m n
  | existsVertex {m n} : Formula P (m + 1) n → Formula P m n
  | existsSet {m n} : Formula P m (n + 1) → Formula P m n

def Formula.eval {P : Type} (S : TransitionSystem P) :
    {m n : ℕ} → Formula P m n → (Fin m → S.Vertex) →
    (Fin n → Set S.Vertex) → Prop
  | _, _, .equal x y, ρ, _ => ρ x = ρ y
  | _, _, .initial x, ρ, _ => ρ x = S.initial
  | _, _, .proposition p x, ρ, _ => p ∈ S.valuation (ρ x)
  | _, _, .edge x y, ρ, _ => S.edge (ρ x) (ρ y)
  | _, _, .member x X, ρ, σ => ρ x ∈ σ X
  | _, _, .neg φ, ρ, σ => ¬ φ.eval S ρ σ
  | _, _, .disj φ ψ, ρ, σ => φ.eval S ρ σ ∨ ψ.eval S ρ σ
  | _, _, .existsVertex φ, ρ, σ => ∃ v, φ.eval S (Fin.cases v ρ) σ
  | _, _, .existsSet φ, ρ, σ => ∃ X, φ.eval S ρ (Fin.cases X σ)

abbrev Sentence (P : Type) := Formula P 0 0

def Models {P : Type} (S : TransitionSystem P) (φ : Sentence P) : Prop :=
  φ.eval S Fin.elim0 Fin.elim0

end Lax369799.MonadicSecondOrder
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
namespace Lax369799.FiniteModelChecking

abbrev Graph (P : Type) (k : ℕ) :=
  Fin (k+1) × (Fin (k+1) → Fin (k+1) → Bool) × (Fin (k+1) → P → Bool)

def msoCheck {P : Type} {k : ℕ} (G : Graph P k) :
    {m n : ℕ} → MonadicSecondOrder.Formula P m n → (Fin m → Fin (k+1)) →
      (Fin n → Fin (k+1) → Bool) → Bool
  | _, _, .equal x y, ρ, _ => decide (ρ x = ρ y)
  | _, _, .initial x, ρ, _ => decide (ρ x = G.1)
  | _, _, .proposition p x, ρ, _ => G.2.2 (ρ x) p
  | _, _, .edge x y, ρ, _ => G.2.1 (ρ x) (ρ y)
  | _, _, .member x X, ρ, σ => σ X (ρ x)
  | _, _, .neg φ, ρ, σ => !(msoCheck G φ ρ σ)
  | _, _, .disj φ ψ, ρ, σ => msoCheck G φ ρ σ || msoCheck G ψ ρ σ
  | _, _, .existsVertex φ, ρ, σ => decide (∃ v,msoCheck G φ (Fin.cases v ρ) σ = true)
  | _, _, .existsSet φ, ρ, σ => decide (∃ X : Fin (k+1) → Bool,msoCheck G φ ρ (Fin.cases X σ) = true)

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

def mso {P : Type} {k : ℕ} (G : Graph P k) (φ : MonadicSecondOrder.Sentence P) : Bool :=
  msoCheck G φ Fin.elim0 Fin.elim0

def mu {P : Type} {k : ℕ} (G : Graph P k) (φ : ModalMuCalculus.Sentence P) : Bool :=
  muCheck G φ Fin.elim0 G.1

end Lax369799.FiniteModelChecking
end

-- Lax369799.FiniteTesting
section
namespace Lax369799.FiniteTesting

open FiniteModelChecking

def valid {P : Type} {k : ℕ} (G : Graph P k) : Bool :=
  decide (∀ X : Fin (k+1) → Bool,X G.1 = true →
    (∀ v w,X v = true → G.2.1 v w = true → X w = true) → ∀ v,X v = true)

def agree {P : Type} {k : ℕ} (G : Graph P k) (φ : MonadicSecondOrder.Sentence P)
    (ψ : ModalMuCalculus.Sentence P) : Bool :=
  if valid G then (mso G φ == mu G ψ) else true

def test {P : Type} [Fintype P] [Encodable P] [DecidableEq P] (K : ℕ)
    (φ : MonadicSecondOrder.Sentence P) (ψ : ModalMuCalculus.Sentence P) : Bool :=
  (List.range K).all (fun k => (FiniteModalData.elements (Graph P k)).all (fun G => agree G φ ψ))

open TransitionSystems

axiom test_correct {P : Type} [Fintype P] [Encodable P] [DecidableEq P] (K : ℕ)
    (φ : MonadicSecondOrder.Sentence P) (ψ : ModalMuCalculus.Sentence P) :
    test K φ ψ = true ↔ ∀ S : TransitionSystem P,S.size ≤ K →
      (MonadicSecondOrder.Models S φ ↔ ModalMuCalculus.Models S ψ)

end Lax369799.FiniteTesting
end
