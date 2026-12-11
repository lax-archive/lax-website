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

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata
end Lax369799.UnfoldAutomata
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

end Lax369799.OmegaProducts
end

-- Lax369799.LinkedPairFactorizations
section
namespace Lax369799.LinkedPairFactorizations

open WordFactorization OmegaProducts

axiom recurrent_factorization {M V : Type} [Monoid M] [Finite V] {u : ℕ}
    (f : Fin u → M) (P : M → M → Prop) (w : ℕ → Fin u) (v : ℕ → V)
    (h : Accepts f P w) :
    ∃ (a e : M) (c : ℕ → ℕ) (r : V), P a e ∧ e * e = e ∧ a * e = a ∧
      StrictMono c ∧ 0 < c 0 ∧ (∀ i, v (c i) = r) ∧
      (∀ i, block (f ∘ w) 0 (c i) = a) ∧
      (∀ i j, i < j → block (f ∘ w) (c i) (c j) = e)

end Lax369799.LinkedPairFactorizations
end
