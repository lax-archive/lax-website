-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Bipartite
import Mathlib.Combinatorics.SimpleGraph.Matching
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax271696.GraphEncoding
section
namespace Lax271696.GraphEncoding

/-- The number of vertices declared by a word: its first entry. -/
def vertexCount (x : List ℕ) : ℕ := x.getD 0 0

/-- The number of edges declared by a word: its second entry. -/
def edgeCount (x : List ℕ) : ℕ := x.getD 1 0

/-- The `i`-th offset of a word: the `n+1` offsets follow the two
header entries. -/
def offset (x : List ℕ) (i : ℕ) : ℕ := x.getD (2 + i) 0

/-- The `j`-th entry of the target array of a word, which follows the
header and the offsets. -/
def target (x : List ℕ) (j : ℕ) : ℕ := x.getD (3 + vertexCount x + j) 0

end Lax271696.GraphEncoding
end

-- Lax117284.BipartiteGraph
section
namespace Lax117284.BipartiteGraph

open Lax271696.GraphEncoding

/-- The number of left vertices a word declares: its last entry. -/
def leftCount (x : List ℕ) : ℕ := x.getLastD 0

end Lax117284.BipartiteGraph
end

-- Lax117284.BipartiteMatching
section
namespace Lax117284.BipartiteMatching
end Lax117284.BipartiteMatching
end

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax808846.RamComputes
section
namespace Lax808846.RamComputes
end Lax808846.RamComputes
end

-- Lax117284.BipartiteDecision
section
namespace Lax117284.BipartiteDecision

open Lax808846.Ram Lax808846.RamComputes Lax117284.BipartiteGraph Lax117284.BipartiteMatching

open Lax271696.GraphEncoding

/-- **A well-formed bipartite word**: at least as many vertices as left vertices, the length of
a compressed sparse row block plus the split, offsets starting at `0`, ending at twice the edge
count and nondecreasing, every target a vertex, and every listed edge crossing the split. -/
structure WellFormed (x : List ℕ) : Prop where
  /-- The left vertices are among the vertices. -/
  left_le : leftCount x ≤ vertexCount x
  /-- The compressed sparse row block, then the split. -/
  length_eq : x.length = 4 + vertexCount x + 2 * edgeCount x
  /-- The first offset is `0`. -/
  offset_zero : offset x 0 = 0
  /-- The last offset is twice the edge count. -/
  offset_last : offset x (vertexCount x) = 2 * edgeCount x
  /-- The offsets are nondecreasing. -/
  offset_mono : ∀ i < vertexCount x, offset x i ≤ offset x (i + 1)
  /-- Every target is a vertex. -/
  target_lt : ∀ j < 2 * edgeCount x, target x j < vertexCount x
  /-- Every listed edge crosses the split. -/
  crosses : ∀ u < vertexCount x, ∀ j, offset x u ≤ j → j < offset x (u + 1) →
    (u < leftCount x ↔ leftCount x ≤ target x j)

end Lax117284.BipartiteDecision
end
