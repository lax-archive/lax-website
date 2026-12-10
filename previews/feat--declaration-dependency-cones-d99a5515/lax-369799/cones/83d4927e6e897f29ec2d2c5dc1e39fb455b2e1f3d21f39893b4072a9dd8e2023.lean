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
namespace Lax369799.MonadicSecondOrder.Formula.eval
end Lax369799.MonadicSecondOrder.Formula.eval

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

abbrev Sentence (P : Type) := Formula P 0 0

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
namespace Lax369799.SetLogic.Formula.eval
end Lax369799.SetLogic.Formula.eval

namespace Lax369799.SetLogic

open TransitionSystems

inductive Formula (P : Type) : Type → Type 1
  | subset {X} : X → X → Formula P X
  | initial {X} : X → Formula P X
  | proposition {X} : P → X → Formula P X
  | edge {X} : X → X → Formula P X
  | neg {X} : Formula P X → Formula P X
  | disj {X} : Formula P X → Formula P X → Formula P X
  | existsSet {X} : Formula P (Option X) → Formula P X

def Formula.conj {P X : Type} (φ ψ : Formula P X) : Formula P X :=
  .neg (.disj (.neg φ) (.neg ψ))

def Formula.empty {P X : Type} (x : X) : Formula P X :=
  .neg (.existsSet (.neg (.subset (.some x) .none)))

def Formula.singleton {P X : Type} (x : X) : Formula P X :=
  .conj (.neg (.empty x)) (.neg (.existsSet
    (.conj (.subset .none (.some x))
      (.conj (.neg (.empty .none)) (.neg (.subset (.some x) .none))))))

end Lax369799.SetLogic
end

-- Lax369799.SetLogicTranslation
section
namespace Lax369799.SetLogicTranslation

open TransitionSystems

def translate {P : Type} : {m n : ℕ} → MonadicSecondOrder.Formula P m n →
    {X : Type} → (Fin m → X) → (Fin n → X) → SetLogic.Formula P X
  | _, _, .equal x y, _, xv, _ => (SetLogic.Formula.subset (xv x) (xv y)).conj (.subset (xv y) (xv x))
  | _, _, .initial x, _, xv, _ => .initial (xv x)
  | _, _, .proposition p x, _, xv, _ => .proposition p (xv x)
  | _, _, .edge x y, _, xv, _ => .edge (xv x) (xv y)
  | _, _, .member x Y, _, xv, sv => .subset (xv x) (sv Y)
  | _, _, .neg φ, _, xv, sv => .neg (translate φ xv sv)
  | _, _, .disj φ ψ, _, xv, sv => .disj (translate φ xv sv) (translate ψ xv sv)
  | _, _, .existsVertex φ, _, xv, sv => .existsSet
      ((SetLogic.Formula.singleton .none).conj (translate φ (Fin.cases .none (fun i => .some (xv i))) (fun i => .some (sv i))))
  | _, _, .existsSet φ, _, xv, sv => .existsSet
      (translate φ (fun i => .some (xv i)) (Fin.cases .none (fun i => .some (sv i))))

end Lax369799.SetLogicTranslation
end

-- Lax369799.QuantitativeRecognition
section
namespace Lax369799.QuantitativeRecognition

open RankedSystems Algebras SetLogic

def logicBound {P : Type} : {X : Type} → Formula P X → ℕ → ℕ
  | _, .subset _ _, k => 2 ^ (4*(k+1))
  | _, .initial _, k => 2 ^ (4*(k+1))
  | _, .proposition _ _, k => 2 ^ (4*(k+1))
  | _, .edge _ _, k => 2 ^ (4*(k+1))
  | _, .neg φ, k => logicBound φ k
  | _, .disj φ ψ, k => logicBound φ k * logicBound ψ k
  | _, .existsSet φ, k => 2 ^ logicBound φ k

def msoBound {P : Type} (φ : MonadicSecondOrder.Sentence P) : ℕ → ℕ :=
  logicBound (SetLogicTranslation.translate φ (X := Empty) Fin.elim0 Fin.elim0)

end Lax369799.QuantitativeRecognition
end

-- Lax369799.QuantitativeProfiles
section
namespace Lax369799.QuantitativeProfiles

def entryBound (f : ℕ → ℕ) (bound n : ℕ) : ℕ :=
  ∑ k ∈ Finset.range (n*bound+1),f k*n^k

def quotientBound (f : ℕ → ℕ) (n : ℕ) : ℕ :=
  2 ^ (2*entryBound f (f 1+1) n)

open RankedSystems Algebras QuantitativeRecognition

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

def safraBound (n : ℕ) : ℕ := (2^(n+1))^((n+2)^n)

def stateBound (n : ℕ) : ℕ := safraBound n * (safraBound n)^(safraBound n)

open UnfoldAutomata OmegaDeterminization

end Lax369799.QuantitativeDeterminization
end

-- Lax369799.QuantitativeWordConditions
section
namespace Lax369799.QuantitativeWordConditions

def buchiBound (u : ℕ) : ℕ := 4*(u+1)^3

def stateBound (u z : ℕ) : ℕ :=
  QuantitativeDeterminization.stateBound (buchiBound u) * (z^z+z+1)

open UnfoldAutomata

end Lax369799.QuantitativeWordConditions
end

-- Lax369799.QuantitativeAutomata
section
namespace Lax369799.QuantitativeAutomata

def unaryBound (f : ℕ → ℕ) := QuantitativeProfiles.quotientBound f 1

def nullaryBound (f : ℕ → ℕ) := QuantitativeProfiles.quotientBound f 0

def stateBound (f : ℕ → ℕ) :=
  QuantitativeWordConditions.stateBound (unaryBound f) (nullaryBound f)

open TransitionEncoding UnfoldAutomata

end Lax369799.QuantitativeAutomata
end

-- Lax369799.QuantitativeFiniteTheorem
section
namespace Lax369799.QuantitativeFiniteTheorem

def modelBound {P : Type} (φ : MonadicSecondOrder.Sentence P) : ℕ :=
  QuantitativeAutomata.stateBound (QuantitativeRecognition.msoBound φ)

open TransitionEncoding TransitionSystems UnfoldAutomata ParityWinningRegions

open TransitionEncoding TransitionSystems UnfoldAutomata ParityWinningRegions

end Lax369799.QuantitativeFiniteTheorem
end

-- Lax369799.EffectiveFiniteTranslation
section
namespace Lax369799.EffectiveFiniteTranslation

open ModalMuCalculus

def conjunction {P : Type} (φ ψ : MonadicSecondOrder.Sentence P) : MonadicSecondOrder.Sentence P :=
  .neg (.disj (.neg φ) (.neg ψ))

def difference {P : Type} (ψ χ : Sentence P) : MonadicSecondOrder.Sentence P :=
  .disj (conjunction (UnrestrictedLogic.sentence ψ) (.neg (UnrestrictedLogic.sentence χ)))
    (conjunction (.neg (UnrestrictedLogic.sentence ψ)) (UnrestrictedLogic.sentence χ))

def separationBound {P : Type} (cs : List (Sentence P)) : ℕ :=
  ((cs.product cs).map (fun e => QuantitativeFiniteTheorem.modelBound (difference e.1 e.2))).foldr max 0

open TransitionSystems

end Lax369799.EffectiveFiniteTranslation
end
