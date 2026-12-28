-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.ModelTheory.Graph
import Mathlib.ModelTheory.Semantics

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

/-- The graph `G` as a mathlib `SimpleGraph` on its vertices
`0, 1, …, n - 1`, with the same adjacency. -/
def Graph.toSimpleGraph (G : Graph) : SimpleGraph (Fin G.n) where
  Adj := G.Adj
  symm := ⟨G.symm⟩
  loopless := ⟨G.loopless⟩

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

-- Lax185574.PhiPsiPatterns
section
namespace Lax185574.PhiPsiPatterns

open FirstOrder FirstOrder.Language

universe u

variable {V : Type u}

/-- `G ⊨ φ(ā, c)` for a formula `φ(x̄, z)` of the language of graphs. -/
def Holds (G : SimpleGraph V) {p : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1)) (a : Fin p → V) (c : V) :
    Prop :=
  @Formula.Realize Language.graph V G.structure _ φ (Sum.elim a ![c])

/-- The tuples `a i`, `b j` and the vertices `c i j` form a
`(φ, ψ)`-pattern of order `s × t` in `G`. -/
def IsPattern (G : SimpleGraph V) {p p' : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1))
    (ψ : Language.graph.Formula (Fin p' ⊕ Fin 1)) {s t : ℕ}
    (a : Fin s → Fin p → V) (b : Fin t → Fin p' → V) (c : Fin s → Fin t → V) :
    Prop :=
  ∀ i j,
    (Holds G φ (a i) (c i j) ∧ ∀ i', i < i' → ¬ Holds G φ (a i') (c i j)) ∧
    (Holds G ψ (b j) (c i j) ∧ ∀ j', j < j' → ¬ Holds G ψ (b j') (c i j))

/-- `G` contains a `(φ, ψ)`-pattern of order `s × t`. -/
def HasPattern (G : SimpleGraph V) {p p' : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1))
    (ψ : Language.graph.Formula (Fin p' ⊕ Fin 1)) (s t : ℕ) : Prop :=
  ∃ (a : Fin s → Fin p → V) (b : Fin t → Fin p' → V) (c : Fin s → Fin t → V),
    IsPattern G φ ψ a b c

end Lax185574.PhiPsiPatterns
end

-- Lax185574.PhiPatterns
section
namespace Lax185574.PhiPatterns

open FirstOrder FirstOrder.Language

open Lax185574.PhiPsiPatterns

universe u

variable {V : Type u}

/-- The formula `E(y, z)`. -/
def edgeFormula : Language.graph.Formula (Fin 1 ⊕ Fin 1) :=
  Relations.formula₂ Language.adj (Term.var (Sum.inl 0)) (Term.var (Sum.inr 0))

/-- `G` contains a `φ`-pattern of order `s × t`: a `(φ, E)`-pattern or a
`(φ, ¬E)`-pattern. -/
def HasPhiPattern (G : SimpleGraph V) {p : ℕ}
    (φ : Language.graph.Formula (Fin p ⊕ Fin 1)) (s t : ℕ) : Prop :=
  HasPattern G φ edgeFormula s t ∨ HasPattern G φ edgeFormula.not s t

end Lax185574.PhiPatterns
end

-- Lax185574.ForbiddenPhiPatterns
section
namespace Lax185574.ForbiddenPhiPatterns

open FirstOrder FirstOrder.Language

open Lax185574.Graphs Lax185574.MonadicDependence Lax185574.PhiPatterns

/-- **Forbidden `φ`-patterns.** No graph of a monadically dependent
class contains a `φ`-pattern of order `t × t`, for some `t` depending on
the class and `φ`. -/
axiom forbidden_phi_patterns (C : GraphClass) (hC : MonadicallyDependent C)
    {p : ℕ} (φ : Language.graph.Formula (Fin p ⊕ Fin 1)) :
    ∃ t : ℕ, ∀ G ∈ C, ¬ HasPhiPattern G.toSimpleGraph φ t t

end Lax185574.ForbiddenPhiPatterns
end
