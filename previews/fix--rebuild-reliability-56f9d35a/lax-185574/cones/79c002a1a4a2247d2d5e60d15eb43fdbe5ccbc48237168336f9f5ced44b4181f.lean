-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation

-- Lax185574.Graphs
section
namespace Lax185574.Graphs

/-- A graph on the vertices `0, 1, …, n - 1`. -/
structure Graph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The adjacency relation. -/
  Adj : Fin n → Fin n → Prop
  /-- Adjacency is symmetric. -/
  symm : ∀ u v, Adj u v → Adj v u
  /-- No vertex is adjacent to itself. -/
  loopless : ∀ v, ¬ Adj v v

/-- A graph class: a set of graphs. -/
abbrev GraphClass : Type := Set Graph

end Lax185574.Graphs
end

-- Lax185574.FirstOrderLogic
section
namespace Lax185574.FirstOrderLogic

open Lax185574.Graphs

/-- First-order formulas on graphs with colors from `K`, whose free
variables are among `x₀, …, x_{n-1}`. -/
inductive Formula (K : Type) : ℕ → Type
  /-- `xᵢ` and `xⱼ` are adjacent. -/
  | adj {n : ℕ} (i j : Fin n) : Formula K n
  /-- `xᵢ` and `xⱼ` are equal. -/
  | eq {n : ℕ} (i j : Fin n) : Formula K n
  /-- Negation. -/
  | not {n : ℕ} (φ : Formula K n) : Formula K n
  /-- Conjunction. -/
  | and {n : ℕ} (φ ψ : Formula K n) : Formula K n
  /-- `∃ xₙ φ`: some vertex can be assigned to `xₙ` so that `φ` holds. -/
  | ex {n : ℕ} (φ : Formula K (n + 1)) : Formula K n
  /-- `xᵢ` has the color `c`. -/
  | color {n : ℕ} (c : K) (i : Fin n) : Formula K n

/-- The formula `φ` holds in the graph `G` with the coloring `col`, when
the free variable `xᵢ` is assigned the vertex `a i`. -/
def Formula.Holds {K : Type} (G : Graph) (col : K → Set (Fin G.n)) :
    {n : ℕ} → Formula K n → (Fin n → Fin G.n) → Prop
  | _, .adj i j, a => G.Adj (a i) (a j)
  | _, .eq i j, a => a i = a j
  | _, .not φ, a => ¬ φ.Holds G col a
  | _, .and φ ψ, a => φ.Holds G col a ∧ ψ.Holds G col a
  | _, .ex φ, a => ∃ v : Fin G.n, φ.Holds G col (Fin.snoc a v)
  | _, .color c i, a => a i ∈ col c

/-- A sentence: a formula without colors and without free variables. -/
abbrev Sentence : Type := Formula Empty 0

/-- The sentence `φ` holds in the graph `G`. -/
def Models (G : Graph) (φ : Sentence) : Prop :=
  φ.Holds G Empty.elim Fin.elim0

@[inherit_doc] scoped infix:50 " ⊨ " => Models

end Lax185574.FirstOrderLogic
end

-- Lax185574.MonadicDependence
section
namespace Lax185574.MonadicDependence

open Lax185574.Graphs Lax185574.FirstOrderLogic

/-- The class `C` transduces the class of all graphs: some formula
`ψ(x₀, x₁)` with `k` colors defines every graph `H` on the image of an
injective map `f` into some `k`-colored graph `G ∈ C`. -/
def TransducesAllGraphs (C : GraphClass) : Prop :=
  ∃ (k : ℕ) (ψ : Formula (Fin k) 2),
    ∀ H : Graph, ∃ G ∈ C, ∃ (col : Fin k → Set (Fin G.n)) (f : Fin H.n ↪ Fin G.n),
      ∀ u v : Fin H.n, u ≠ v → (H.Adj u v ↔ ψ.Holds G col ![f u, f v])

/-- A graph class is monadically dependent if it does not transduce the
class of all graphs. -/
def MonadicallyDependent (C : GraphClass) : Prop :=
  ¬ TransducesAllGraphs C

end Lax185574.MonadicDependence
end

-- Lax185574.IndependenceProperty
section
namespace Lax185574.IndependenceProperty

open Lax185574.Graphs Lax185574.FirstOrderLogic Lax185574.MonadicDependence

/-- The formula `φ(x̄, ȳ)` with `k` colors, whose free variables are a
tuple `x̄` of `p` variables followed by a tuple `ȳ` of `p'` variables,
has the *independence property* on `C`: for every `m` there are a graph
`G ∈ C`, a coloring of `G`, tuples `a i` for `i < m` and tuples `b J`
for `J ⊆ {0, …, m - 1}` such that `φ(a i, b J)` holds exactly when
`i ∈ J`. -/
def HasIP (C : GraphClass) {k p p' : ℕ} (φ : Formula (Fin k) (p + p')) : Prop :=
  ∀ m : ℕ, ∃ G ∈ C, ∃ (col : Fin k → Set (Fin G.n)) (a : Fin m → Fin p → Fin G.n)
    (b : Finset (Fin m) → Fin p' → Fin G.n),
    ∀ (i : Fin m) (J : Finset (Fin m)), φ.Holds G col (Fin.append (a i) (b J)) ↔ i ∈ J

/-- A graph class is monadically dependent if and only if no formula
`φ(x, y)` of colored graphs, in two single variables, has the
independence property on it. -/
axiom monadicallyDependent_iff_forall_not_hasIP (C : GraphClass) :
    MonadicallyDependent C ↔ ∀ (k : ℕ) (φ : Formula (Fin k) (1 + 1)), ¬ HasIP C φ

end Lax185574.IndependenceProperty
end
