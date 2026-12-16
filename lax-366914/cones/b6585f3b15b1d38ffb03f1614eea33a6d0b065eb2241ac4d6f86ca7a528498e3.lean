-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Segment
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Combinatorics.SimpleGraph.Finite
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Order.ConditionallyCompleteLattice.Basic
import Mathlib.Order.Lattice.Nat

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

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax783278.Encoding
section
namespace Lax783278.Encoding
end Lax783278.Encoding
end

-- Lax366914.Target
section
namespace Lax366914.Target

open scoped Classical

open Lax783278.Encoding Lax434930.PolynomialTime

variable {V : Type} [Fintype V]

def DegreeAtMost (G : SimpleGraph V) (k : ℕ) : Prop :=
  ∀ v : V, (Finset.univ.filter (fun u => G.Adj v u)).card ≤ k

/-- Increasing ranks give the order of deletion. -/
def ThreeDegenerate (G : SimpleGraph V) : Prop :=
  ∃ rank : V → ℕ, Function.Injective rank ∧
    ∀ v : V, (Finset.univ.filter (fun u => G.Adj v u ∧ rank v < rank u)).card ≤ 3

def Eligible (G : SimpleGraph V) : Prop :=
  G.Connected ∧ Lax68.Planar.IsPlanar G ∧ DegreeAtMost G 311 ∧ ThreeDegenerate G

end Lax366914.Target
end
