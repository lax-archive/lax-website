-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.Monotone.Basic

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

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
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

namespace Lax369799.UnfoldAutomata

open RankedSystems Morphisms Algebras

structure WordCondition (unary nullary : ℕ) where
  states : ℕ
  initial : Fin states
  step : Fin states → (Fin unary ⊕ Fin nullary) → Fin states
  priority : Fin states → ℕ
  final : Set (Fin states)

def WordCondition.run {u z : ℕ} (D : WordCondition u z) (w : ℕ → Fin u) : ℕ → Fin D.states
  | 0 => D.initial
  | n + 1 => D.step (D.run w n) (.inl (w n))

def WordCondition.AcceptsInfinite {u z : ℕ} (D : WordCondition u z)
    (w : ℕ → Fin u) : Prop :=
  ∃ c, Even c ∧ (∀ N, ∃ n, N ≤ n ∧ D.priority (D.run w n) = c) ∧
    ∀ b, b < c → ∃ N, ∀ n, N ≤ n → D.priority (D.run w n) ≠ b

end Lax369799.UnfoldAutomata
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

/-- Product of the half-open interval of letters [i,j). -/
def block {M : Type} [Monoid M] (w : ℕ → M) (i j : ℕ) : M :=
  ((List.range' i (j - i)).map w).prod

end Lax369799.WordFactorization
end

-- Lax369799.OmegaProducts
section
namespace Lax369799.OmegaProducts

open UnfoldAutomata WordFactorization

def Accepts {M : Type} [Monoid M] {u : ℕ} (f : Fin u → M)
    (P : M → M → Prop) (w : ℕ → Fin u) : Prop :=
  ∃ (a e : M) (cut : ℕ → ℕ), P a e ∧ e * e = e ∧ a * e = a ∧
    StrictMono cut ∧ 0 < cut 0 ∧ block (f ∘ w) 0 (cut 0) = a ∧
    ∀ i, block (f ∘ w) (cut i) (cut (i + 1)) = e

axiom regular {M : Type} [Monoid M] [Finite M] {u z : ℕ}
    (f : Fin u → M) (P : M → M → Prop) :
    ∃ D : WordCondition u z, ∀ w, D.AcceptsInfinite w ↔ Accepts f P w

end Lax369799.OmegaProducts
end
