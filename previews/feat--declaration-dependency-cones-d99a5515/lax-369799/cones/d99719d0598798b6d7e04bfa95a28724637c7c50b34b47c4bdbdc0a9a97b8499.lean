-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.Nat.Even
import Mathlib.Algebra.Group.WithOne.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.ProdSigma
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Encodable.Pi
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic
import Mathlib.Order.FixedPoints
import Mathlib.Order.Monotone.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.SetTheory.Cardinal.NatCard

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
namespace Lax369799.UnrestrictedLogic.msoEval
end Lax369799.UnrestrictedLogic.msoEval

namespace Lax369799.UnrestrictedLogic.muEval
end Lax369799.UnrestrictedLogic.muEval

namespace Lax369799.UnrestrictedLogic

open UnrestrictedTransitionSystems

def conjunction {P : Type} {m n : ℕ}
    (φ ψ : MonadicSecondOrder.Formula P m n) : MonadicSecondOrder.Formula P m n :=
  .neg (.disj (.neg φ) (.neg ψ))

def implication {P : Type} {m n : ℕ}
    (φ ψ : MonadicSecondOrder.Formula P m n) : MonadicSecondOrder.Formula P m n :=
  .disj (.neg φ) ψ

def allVertex {P : Type} {m n : ℕ}
    (φ : MonadicSecondOrder.Formula P (m + 1) n) : MonadicSecondOrder.Formula P m n :=
  .neg (.existsVertex (.neg φ))

def allSet {P : Type} {m n : ℕ}
    (φ : MonadicSecondOrder.Formula P m (n + 1)) : MonadicSecondOrder.Formula P m n :=
  .neg (.existsSet (.neg φ))

/-- Translate satisfaction at a designated first-order variable. -/
def translate {P : Type} : {n : ℕ} → ModalMuCalculus.Formula P n →
    {m : ℕ} → Fin m → MonadicSecondOrder.Formula P m n
  | _, .top, _, x => .equal x x
  | _, .bot, _, x => .neg (.equal x x)
  | _, .proposition p, _, x => .proposition p x
  | _, .negProposition p, _, x => .neg (.proposition p x)
  | _, .variable i, _, x => .member x i
  | _, .conj φ ψ, _, x => conjunction (translate φ x) (translate ψ x)
  | _, .disj φ ψ, _, x => .disj (translate φ x) (translate ψ x)
  | _, .diamond φ, _, x => .existsVertex (conjunction (.edge x.succ 0) (translate φ 0))
  | _, .box φ, _, x => allVertex (implication (.edge x.succ 0) (translate φ 0))
  | _, .mu φ, _, x => allSet (implication
      (allVertex (implication (translate φ 0) (.member 0 0))) (.member x 0))
  | _, .nu φ, _, x => .existsSet (conjunction (.member x 0)
      (allVertex (implication (.member 0 0) (translate φ 0))))

def sentence {P : Type} (φ : ModalMuCalculus.Sentence P) : MonadicSecondOrder.Sentence P :=
  .existsVertex (conjunction (.initial 0) (translate φ 0))

end Lax369799.UnrestrictedLogic
end

-- Lax369799.FiniteModelChecking
section
namespace Lax369799.FiniteModelChecking
end Lax369799.FiniteModelChecking

namespace Lax369799.FiniteModelChecking.msoCheck
end Lax369799.FiniteModelChecking.msoCheck

namespace Lax369799.FiniteModelChecking.muCheck
end Lax369799.FiniteModelChecking.muCheck
end

-- Lax369799.FiniteTesting
section
namespace Lax369799.FiniteTesting
end Lax369799.FiniteTesting
end

-- Lax369799.ModalSmallModels
section
namespace Lax369799.ModalSmallModels
end Lax369799.ModalSmallModels
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations
end Lax369799.FinitePresentations

namespace Lax369799.FinitePresentations.FiniteSystem
end Lax369799.FinitePresentations.FiniteSystem

namespace Lax369799.FinitePresentations.PresentationIso
end Lax369799.FinitePresentations.PresentationIso

namespace Lax369799.FinitePresentations.sumPresentation
end Lax369799.FinitePresentations.sumPresentation
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions
end Lax369799.Resolutions

namespace Lax369799.Resolutions.FlattenResolution
end Lax369799.Resolutions.FlattenResolution
end

-- Lax369799.FlatteningTheorems
section
namespace Lax369799.FlatteningTheorems
end Lax369799.FlatteningTheorems
end

-- Lax369799.Renaming
section
namespace Lax369799.Renaming
end Lax369799.Renaming
end

-- Lax369799.SupportedSystems
section
namespace Lax369799.SupportedSystems
end Lax369799.SupportedSystems
end

-- Lax369799.SupportedAlgebras
section
namespace Lax369799.SupportedAlgebras
end Lax369799.SupportedAlgebras

namespace Lax369799.SupportedAlgebras.Algebra
end Lax369799.SupportedAlgebras.Algebra
end

-- Lax369799.BisimAutomatonTheorem
section
namespace Lax369799.BisimAutomatonTheorem
end Lax369799.BisimAutomatonTheorem
end

-- Lax369799.FiniteContexts
section
namespace Lax369799.FiniteContexts
end Lax369799.FiniteContexts

namespace Lax369799.FiniteContexts.Context
end Lax369799.FiniteContexts.Context

namespace Lax369799.FiniteContexts.substitution
end Lax369799.FiniteContexts.substitution
end

-- Lax369799.FiniteContextualOrder
section
namespace Lax369799.FiniteContextualOrder
end Lax369799.FiniteContextualOrder
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra

namespace Lax369799.FiniteSyntacticAlgebra.Algebra
end Lax369799.FiniteSyntacticAlgebra.Algebra
end

-- Lax369799.SetAlgebras
section
namespace Lax369799.SetAlgebras
end Lax369799.SetAlgebras

namespace Lax369799.SetAlgebras.SetAlgebra
end Lax369799.SetAlgebras.SetAlgebra

namespace Lax369799.SetAlgebras.SetAlgebraMorphism
end Lax369799.SetAlgebras.SetAlgebraMorphism
end

-- Lax369799.SyntacticOrder
section
namespace Lax369799.SyntacticOrder
end Lax369799.SyntacticOrder

namespace Lax369799.SyntacticOrder.SyntacticAlgebra
end Lax369799.SyntacticOrder.SyntacticAlgebra
end

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance
end Lax369799.FiniteAcceptance
end

-- Lax369799.MSORecognition
section
namespace Lax369799.MSORecognition
end Lax369799.MSORecognition
end

-- Lax369799.SetLogic
section
namespace Lax369799.SetLogic
end Lax369799.SetLogic

namespace Lax369799.SetLogic.Formula
end Lax369799.SetLogic.Formula

namespace Lax369799.SetLogic.Formula.disj
end Lax369799.SetLogic.Formula.disj

namespace Lax369799.SetLogic.Formula.edge
end Lax369799.SetLogic.Formula.edge

namespace Lax369799.SetLogic.Formula.eval
end Lax369799.SetLogic.Formula.eval

namespace Lax369799.SetLogic.Formula.existsSet
end Lax369799.SetLogic.Formula.existsSet

namespace Lax369799.SetLogic.Formula.initial
end Lax369799.SetLogic.Formula.initial

namespace Lax369799.SetLogic.Formula.neg
end Lax369799.SetLogic.Formula.neg

namespace Lax369799.SetLogic.Formula.proposition
end Lax369799.SetLogic.Formula.proposition

namespace Lax369799.SetLogic.Formula.subset
end Lax369799.SetLogic.Formula.subset
end

-- Lax369799.SetLogicTranslation
section
namespace Lax369799.SetLogicTranslation
end Lax369799.SetLogicTranslation

namespace Lax369799.SetLogicTranslation.translate
end Lax369799.SetLogicTranslation.translate
end

-- Lax369799.QuantitativeRecognition
section
namespace Lax369799.QuantitativeRecognition
end Lax369799.QuantitativeRecognition

namespace Lax369799.QuantitativeRecognition.logicBound
end Lax369799.QuantitativeRecognition.logicBound
end

-- Lax369799.QuantitativeProfiles
section
namespace Lax369799.QuantitativeProfiles
end Lax369799.QuantitativeProfiles
end

-- Lax369799.OmegaDeterminization
section
namespace Lax369799.OmegaDeterminization
end Lax369799.OmegaDeterminization

namespace Lax369799.OmegaDeterminization.Buchi
end Lax369799.OmegaDeterminization.Buchi
end

-- Lax369799.InfiniteRamsey
section
namespace Lax369799
end Lax369799

namespace Lax369799.InfiniteRamsey
end Lax369799.InfiniteRamsey
end

-- Lax369799.WordFactorization
section
namespace Lax369799.WordFactorization
end Lax369799.WordFactorization
end

-- Lax369799.OmegaProducts
section
namespace Lax369799.OmegaProducts
end Lax369799.OmegaProducts
end

-- Lax369799.SemigroupFactorization
section
namespace Lax369799.SemigroupFactorization
end Lax369799.SemigroupFactorization
end

-- Lax369799.FiniteBranchWords
section
namespace Lax369799.FiniteBranchWords
end Lax369799.FiniteBranchWords

namespace Lax369799.FiniteBranchWords.chain
end Lax369799.FiniteBranchWords.chain

namespace Lax369799.FiniteBranchWords.machine
end Lax369799.FiniteBranchWords.machine
end

-- Lax369799.UnaryComposition
section
namespace Lax369799.UnaryComposition
end Lax369799.UnaryComposition
end

-- Lax369799.UnaryFactorization
section
namespace Lax369799.UnaryFactorization
end Lax369799.UnaryFactorization
end

-- Lax369799.AlgebraicOmegaWords
section
namespace Lax369799.AlgebraicOmegaWords
end Lax369799.AlgebraicOmegaWords
end

-- Lax369799.CombinedWordCondition
section
namespace Lax369799.CombinedWordCondition
end Lax369799.CombinedWordCondition
end

-- Lax369799.AlgebraicBranchCondition
section
namespace Lax369799.AlgebraicBranchCondition
end Lax369799.AlgebraicBranchCondition
end

-- Lax369799.QuantitativeDeterminization
section
namespace Lax369799.QuantitativeDeterminization
end Lax369799.QuantitativeDeterminization
end

-- Lax369799.QuantitativeWordConditions
section
namespace Lax369799.QuantitativeWordConditions
end Lax369799.QuantitativeWordConditions
end

-- Lax369799.QuantitativeAutomata
section
namespace Lax369799.QuantitativeAutomata
end Lax369799.QuantitativeAutomata
end

-- Lax369799.QuantitativeFiniteTheorem
section
namespace Lax369799.QuantitativeFiniteTheorem
end Lax369799.QuantitativeFiniteTheorem
end

-- Lax369799.EffectiveFiniteTranslation
section
namespace Lax369799.EffectiveFiniteTranslation

open ModalMuCalculus

open TransitionSystems

axiom mu_translation_correct {P : Type} (ψ : Sentence P) (S : TransitionSystem P) :
    Models S ψ ↔ MonadicSecondOrder.Models S (UnrestrictedLogic.sentence ψ)

end Lax369799.EffectiveFiniteTranslation
end
