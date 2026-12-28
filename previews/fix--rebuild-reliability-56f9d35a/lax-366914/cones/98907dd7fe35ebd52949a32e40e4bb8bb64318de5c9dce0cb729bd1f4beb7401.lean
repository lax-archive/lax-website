-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Segment
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Real.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax68.StraightLineDrawings
section
set_option autoImplicit false

namespace Lax68.StraightLineDrawings

abbrev Point := ℝ × ℝ

structure StraightLineDrawing {V : Type*} (G : SimpleGraph V) where
  point : V → Point
  injective : Function.Injective point
  noVertexOnEdge :
    ∀ {a b c : V},
      G.Adj a b →
      c ≠ a →
      c ≠ b →
      point c ∉ segment ℝ (point a) (point b)
  disjointEdges :
    ∀ {a b c d : V},
      G.Adj a b →
      G.Adj c d →
      Disjoint ({a, b} : Set V) ({c, d} : Set V) →
      Disjoint
        (segment ℝ (point a) (point b))
        (segment ℝ (point c) (point d))

def HasStraightLineDrawing {V : Type*} (G : SimpleGraph V) : Prop :=
  Nonempty (StraightLineDrawing G)

end Lax68.StraightLineDrawings
end

-- Lax68.Planar
section
set_option autoImplicit false

namespace Lax68.Planar

/-- Existence of a crossing-free straight-line drawing in the real plane. -/
def IsPlanar {V : Type*} (G : SimpleGraph V) : Prop :=
  StraightLineDrawings.HasStraightLineDrawing G

end Lax68.Planar
end

-- Lax366914.Geography
section
namespace Lax366914.Geography

open scoped Classical

open Lax434930.PolynomialTime

structure Input where
  n : ℕ
  arc : Fin n → Fin n → Prop
  start : Fin n

def underlying (G : Input) : SimpleGraph (Fin G.n) :=
  SimpleGraph.fromRel G.arc

def Bipartition (G : Input) (c : Fin G.n → Bool) : Prop :=
  ∀ u v, G.arc u v → c u ≠ c v

noncomputable def indegree (G : Input) (v : Fin G.n) : ℕ :=
  (Finset.univ.filter fun u => G.arc u v).card

noncomputable def outdegree (G : Input) (v : Fin G.n) : ℕ :=
  (Finset.univ.filter fun u => G.arc v u).card

def OriginalClass (G : Input) : Prop :=
  Lax68.Planar.IsPlanar (underlying G) ∧
  (∃ c, Bipartition G c) ∧
  ∀ v, indegree G v + outdegree G v ≤ 3

def Valid (G : Input) : Prop :=
  OriginalClass G ∧
  (underlying G).Connected ∧
  (∀ v, indegree G v ≤ 2 ∧ outdegree G v ≤ 2) ∧
  indegree G G.start = 0 ∧ 1 ≤ outdegree G G.start

end Lax366914.Geography
end
