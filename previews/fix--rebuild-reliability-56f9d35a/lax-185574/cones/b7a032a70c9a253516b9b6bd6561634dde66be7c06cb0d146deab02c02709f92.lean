-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.Set.Card
import Mathlib.ModelTheory.Basic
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

end

end Lax185574.FirstOrderTypes
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

variable (L) in
/-- The Gaifman graph: distinct elements are adjacent if they occur
together in a tuple of some relation. -/
def gaifmanGraph : SimpleGraph V :=
  SimpleGraph.fromRel fun a b =>
    ∃ (l : ℕ) (R : L.Relations l) (x : Fin l → V),
      Structure.RelMap R x ∧ a ∈ Set.range x ∧ b ∈ Set.range x

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

variable (L) in
/-- `Ball^A_r(ā)`: the elements within distance `r` of some entry of the
tuple `a` in the Gaifman graph. -/
def ball (r : ℕ) {k : ℕ} (a : Fin k → V) : Set V :=
  {b | ∃ i, WithinDist (gaifmanGraph L (V := V)) r (a i) b}

/-- The induced substructure `A[B]` of a relational structure: the
relations of `A`, restricted to `B`. -/
@[implicit_reducible]
def induced [L.IsRelational] (B : Set V) : L.Structure B where
  funMap f := isEmptyElim f
  RelMap R x := Structure.RelMap R (fun i => (x i : V))

end Lax185574.GaifmanGraph
end

-- Lax185574.LocalToGlobal
section
namespace Lax185574.LocalToGlobal

open FirstOrder FirstOrder.Language

open Lax185574.FirstOrderTypes Lax185574.GaifmanGraph

universe u v z

/-- **Local-to-global types.** For a relational structure of arity at
most `α`, the type of quantifier rank `q` of a `k`-tuple is determined
by its type of quantifier rank `q'` in any induced substructure that
contains its ball of radius `7^q`. -/
axiom rankType_eq_of_rankType_induced_eq (k q α : ℕ) :
    ∃ q' : ℕ, ∀ (L : Language.{u, v}) [L.IsRelational],
      (∀ l, α < l → IsEmpty (L.Relations l)) →
      ∀ (V : Type z) [Finite V] [L.Structure V] (B B' : Set V)
        (a : Fin k → B) (b : Fin k → B'),
        ball L (7 ^ q) (Subtype.val ∘ a) ⊆ B →
        ball L (7 ^ q) (Subtype.val ∘ b) ⊆ B' →
        @rankType L B (induced B) q' k a = @rankType L B' (induced B') q' k b →
        rankType (L := L) q (Subtype.val ∘ a) = rankType (L := L) q (Subtype.val ∘ b)

end Lax185574.LocalToGlobal
end
