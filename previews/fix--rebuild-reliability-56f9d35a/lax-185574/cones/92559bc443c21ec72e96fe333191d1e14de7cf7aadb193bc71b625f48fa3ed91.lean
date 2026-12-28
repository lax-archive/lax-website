-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Satisfiability

-- Lax185574.FirstOrderTypes
section
namespace Lax185574.FirstOrderTypes

open FirstOrder FirstOrder.Language

universe u v w z

variable {L : Language.{u, v}}

/-- The quantifier rank of a formula: the nesting depth of its
quantifiers. -/
def quantifierRank {α : Type w} : {n : ℕ} → L.BoundedFormula α n → ℕ
  | _, .falsum => 0
  | _, .equal _ _ => 0
  | _, .rel _ _ => 0
  | _, .imp φ ψ => max (quantifierRank φ) (quantifierRank ψ)
  | _, .all φ => quantifierRank φ + 1

variable {V : Type z}

section

variable [L.Structure V]

/-- The type `tp_q(v̄)` of quantifier rank `q` of the tuple `v`: the
formulas of quantifier rank at most `q`, without parameters, that hold
of `v`. -/
def rankType (q : ℕ) {k : ℕ} (v : Fin k → V) : Set (L.Formula (Fin k)) :=
  {φ | quantifierRank φ ≤ q ∧ φ.Realize v}

/-- `Types_{k,q}(X)`: the types of quantifier rank `q` of the `k`-tuples
from `X`. -/
def types (k q : ℕ) (X : Set V) : Set (Set (L.Formula (Fin k))) :=
  rankType q '' {v : Fin k → V | ∀ i, v i ∈ X}

/-- `|Types_{k,q}(X)|`: the number of types of quantifier rank `q`
realized by `k`-tuples from `X`. -/
noncomputable def typeCount (k q : ℕ) (X : Set V) : ℕ :=
  (types (L := L) k q X).ncard

end

end Lax185574.FirstOrderTypes
end
