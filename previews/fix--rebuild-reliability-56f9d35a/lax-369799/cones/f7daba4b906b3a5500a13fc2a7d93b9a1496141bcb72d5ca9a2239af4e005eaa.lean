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
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Lattice.Fold
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic
import Mathlib.Order.FixedPoints
import Mathlib.Order.Monotone.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.SetTheory.Cardinal.NatCard

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems
end Lax369799.RankedSystems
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

def Bisimulation {P : Type} (S T : TransitionSystem P)
    (R : S.Vertex → T.Vertex → Prop) : Prop :=
  R S.initial T.initial ∧ ∀ v w, R v w →
    S.valuation v = T.valuation w ∧
    (∀ v', S.edge v v' → ∃ w', T.edge w w' ∧ R v' w') ∧
    (∀ w', T.edge w w' → ∃ v', S.edge v v' ∧ R v' w')

def Bisimilar {P : Type} (S T : TransitionSystem P) : Prop :=
  ∃ R, Bisimulation S T R

def BisimulationInvariant {P : Type} (L : Set (TransitionSystem P)) : Prop :=
  ∀ S T, Bisimilar S T → (S ∈ L ↔ T ∈ L)

end Lax369799.TransitionSystems
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding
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
end Lax369799.UnfoldAutomata
end

-- Lax369799.FiniteParityGames
section
namespace Lax369799.FiniteParityGames
end Lax369799.FiniteParityGames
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
namespace Lax369799.ParityGameEquations

open FiniteParityGames ParityWinningRegions ParityFixedPoints

attribute [local instance] Classical.propDecidable

end Lax369799.ParityGameEquations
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

-- Lax369799.SetLogic
section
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

axiom nonempty_bound {P : Type} [Finite P] (φ : MonadicSecondOrder.Sentence P)
    (hφ : BisimulationInvariant {S | MonadicSecondOrder.Models S φ})
    (h : ∃ S,MonadicSecondOrder.Models S φ) :
    ∃ T : TransitionSystem P,T.size ≤ modelBound φ ∧ MonadicSecondOrder.Models T φ

end Lax369799.QuantitativeFiniteTheorem
end
