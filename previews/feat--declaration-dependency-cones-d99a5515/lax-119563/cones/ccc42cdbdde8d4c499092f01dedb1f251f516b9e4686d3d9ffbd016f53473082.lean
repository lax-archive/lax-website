-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Multiset.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax119563.ColoredGraphs
section
namespace Lax119563.ColoredGraphs

/-- A *colored graph* on the vertex set `{0, …, n-1}`, with colors in `ℕ`. -/
structure ColoredGraph where
  /-- The number of vertices. -/
  n : ℕ
  /-- The underlying simple graph; `graph.Adj p q` means that `pq` is an edge. -/
  graph : SimpleGraph (Fin n)
  /-- The vertex coloring. -/
  color : Fin n → ℕ

end Lax119563.ColoredGraphs
end

-- Lax119563.WeisfeilerLeman
section
namespace Lax119563.WeisfeilerLeman.Color
end Lax119563.WeisfeilerLeman.Color

namespace Lax119563.WeisfeilerLeman.color
end Lax119563.WeisfeilerLeman.color

open Lax119563.ColoredGraphs

namespace Lax119563.WeisfeilerLeman

/-- The atomic type of a `k`-tuple: which entries are equal, which entries are adjacent,
and the colors of the entries. -/
structure AtomicType (k : ℕ) where
  eq : Fin k → Fin k → Bool
  adj : Fin k → Fin k → Bool
  color : Fin k → ℕ

open Classical in
/-- The atomic type `atp_G(p̄)` of a tuple of vertices. -/
noncomputable def atp (G : ColoredGraph) {k : ℕ} (p : Fin k → Fin G.n) : AtomicType k :=
    { eq := fun i j => decide (p i = p j)
      adj := fun i j => decide (G.graph.Adj (p i) (p j))
      color := fun i => G.color (p i) }

end Lax119563.WeisfeilerLeman
end
