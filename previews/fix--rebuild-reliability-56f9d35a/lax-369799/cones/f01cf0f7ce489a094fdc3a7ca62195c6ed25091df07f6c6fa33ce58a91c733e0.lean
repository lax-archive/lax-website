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

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems
end Lax369799.TransitionSystems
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

abbrev Sentence (P : Type) := Formula P 0 0

end Lax369799.MonadicSecondOrder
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

def msoEval {P : Type} (S : TransitionSystem P) :
    {m n : ℕ} → MonadicSecondOrder.Formula P m n → (Fin m → S.Vertex) →
      (Fin n → Set S.Vertex) → Prop
  | _, _, .equal x y, ρ, _ => ρ x = ρ y
  | _, _, .initial x, ρ, _ => ρ x = S.initial
  | _, _, .proposition p x, ρ, _ => p ∈ S.valuation (ρ x)
  | _, _, .edge x y, ρ, _ => S.edge (ρ x) (ρ y)
  | _, _, .member x X, ρ, σ => ρ x ∈ σ X
  | _, _, .neg φ, ρ, σ => ¬ msoEval S φ ρ σ
  | _, _, .disj φ ψ, ρ, σ => msoEval S φ ρ σ ∨ msoEval S ψ ρ σ
  | _, _, .existsVertex φ, ρ, σ => ∃ v, msoEval S φ (Fin.cases v ρ) σ
  | _, _, .existsSet φ, ρ, σ => ∃ X, msoEval S φ ρ (Fin.cases X σ)

def MSOModels {P : Type} (S : TransitionSystem P) (φ : MonadicSecondOrder.Sentence P) : Prop :=
  msoEval S φ Fin.elim0 Fin.elim0

def MSODefinable {P : Type} (L : Set (TransitionSystem P)) : Prop :=
  ∃ φ : MonadicSecondOrder.Sentence P, ∀ S, S ∈ L ↔ MSOModels S φ

end Lax369799.UnrestrictedLogic
end
