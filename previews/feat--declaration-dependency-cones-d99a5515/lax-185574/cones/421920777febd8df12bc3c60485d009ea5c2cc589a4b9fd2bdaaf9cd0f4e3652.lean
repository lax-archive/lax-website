-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Embedding.Basic
import Mathlib.ModelTheory.Basic
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Satisfiability
import Mathlib.ModelTheory.Semantics

-- Lax710763.Transductions
section
namespace Lax710763.Transductions.Transduction
end Lax710763.Transductions.Transduction

namespace Lax710763.Transductions

open FirstOrder

universe u v u' v'

/-- The relation symbols of the color language: `k` unary predicates. -/
inductive ColorRel (k : ℕ) : ℕ → Type
  | color (i : Fin k) : ColorRel k 1

/-- The language consisting of `k` unary color predicates and nothing
else. -/
def colorLanguage (k : ℕ) : Language :=
  ⟨fun _ => Empty, ColorRel k⟩
  deriving Language.IsRelational

/-- The language `L` expanded by `k` unary color predicates. -/
abbrev withColors (L : Language.{u, v}) (k : ℕ) : Language :=
  L.sum (colorLanguage k)

/-- The color sets `colors` as a structure of the color language:
`.color i` holds of the elements of `colors i`. -/
@[implicit_reducible]
def colorStructure {M : Type*} {k : ℕ} (colors : Fin k → Set M) :
    (colorLanguage k).Structure M where
  RelMap | .color i => fun x => x 0 ∈ colors i

end Lax710763.Transductions
end

-- Lax185574.Colorings
section
namespace Lax185574.Colorings

open FirstOrder FirstOrder.Language Lax710763.Transductions

universe z

variable {V : Type z}

/-- The expansion `G⁺` of the graph `G` by the color sets `colors`. -/
@[implicit_reducible]
def expansion (G : SimpleGraph V) {c : ℕ} (colors : Fin c → Set V) :
    (withColors Language.graph c).Structure V :=
  @Language.sumStructure _ _ V G.structure (colorStructure colors)

end Lax185574.Colorings
end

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

/-- The type `tp_q(v̄/W)` of quantifier rank `q` of the tuple `v` over
the parameter set `W`: the formulas of quantifier rank at most `q` with
parameters from `W` that hold of `v`. -/
def rankTypeOver (q : ℕ) (W : Set V) {k : ℕ} (v : Fin k → V) :
    Set (L.Formula (Fin k ⊕ W)) :=
  {φ | quantifierRank φ ≤ q ∧ φ.Realize (Sum.elim v Subtype.val)}

/-- `Types_{k,q}(X/Y)`: the types of quantifier rank `q` over `Y` of the
`k`-tuples from `X`. -/
def typesOver (k q : ℕ) (X Y : Set V) : Set (Set (L.Formula (Fin k ⊕ Y))) :=
  rankTypeOver q Y '' {v : Fin k → V | ∀ i, v i ∈ X}

end

/-- `|Types_{k,q}(X/Y)|`: the number of types of quantifier rank `q` over
`Y` realized by `k`-tuples from `X`, in the structure `M`. -/
noncomputable def typeCountOver (M : L.Structure V) (k q : ℕ) (X Y : Set V) : ℕ :=
  (@typesOver L V M k q X Y).ncard

end Lax185574.FirstOrderTypes
end

-- Lax185574.GaifmanGraph
section
namespace Lax185574.GaifmanGraph

open FirstOrder FirstOrder.Language

universe u v z

variable {L : Language.{u, v}} {V : Type z} [L.Structure V]

/-- The vertices `u` and `v` of the graph `G` are within distance `d`:
some walk from `u` to `v` has length at most `d`. -/
def WithinDist {W : Type*} (G : SimpleGraph W) (d : ℕ) (u v : W) : Prop :=
  ∃ p : G.Walk u v, p.length ≤ d

end Lax185574.GaifmanGraph
end

-- Lax185574.GraphBalls
section
namespace Lax185574.GraphBalls

open Lax185574.GaifmanGraph

universe u

variable {V : Type u}

/-- `Ball^G_r[C]`: the vertices within distance `r` of some vertex of
`C`. -/
def graphBall (G : SimpleGraph V) (r : ℕ) (C : Set V) : Set V :=
  {w | ∃ c ∈ C, WithinDist G r c w}

end Lax185574.GraphBalls
end

-- Lax185574.SeparatingTypes
section
namespace Lax185574.SeparatingTypes

open FirstOrder FirstOrder.Language Lax710763.Transductions

open Lax185574.FirstOrderTypes Lax185574.GraphBalls Lax185574.Colorings

universe z

/-- **Few types far from a parameter set.** In a graph with `c` unary
predicates, the `k`-tuples of vertices at distance more than `r(q)` from
`U` realize at most `T(q, k, c)` types of quantifier rank `q` over
`U`. -/
axiom typeCountOver_far_le (q : ℕ) :
    ∃ r : ℕ, ∀ k c : ℕ, ∃ T : ℕ,
      ∀ (V : Type z) [Finite V] (G : SimpleGraph V) (colors : Fin c → Set V)
        (U : Set V),
        @typeCountOver (withColors Language.graph c) V (expansion G colors) k q
            (graphBall G r U)ᶜ U ≤ T

end Lax185574.SeparatingTypes
end
