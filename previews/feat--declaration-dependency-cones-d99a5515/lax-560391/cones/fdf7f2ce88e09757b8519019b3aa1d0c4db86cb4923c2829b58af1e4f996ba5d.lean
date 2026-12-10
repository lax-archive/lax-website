-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Order.Lattice.Nat

-- Lax560391.ChordalGraphs
section
namespace Lax560391.ChordalGraphs

/-- The next vertex index, wrapping from the last index to zero. -/
def cyclicSucc (n : ℕ) (hn : 0 < n) (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ hn⟩

/-- A chordless cycle of length at least four. -/
def HasInducedLongCycle {V : Type} (G : SimpleGraph V) : Prop :=
  ∃ n : ℕ, ∃ hn : 4 ≤ n,
    let next := cyclicSucc n (lt_of_lt_of_le (by decide : 0 < 4) hn)
    ∃ f : Fin n ↪ V,
    (∀ i : Fin n, G.Adj (f i) (f (next i))) ∧
    (∀ i j : Fin n, i ≠ j → j ≠ next i → i ≠ next j →
      ¬ G.Adj (f i) (f j))

/-- No induced cycle of length at least four. -/
def IsChordal {V : Type} (G : SimpleGraph V) : Prop :=
  ¬ HasInducedLongCycle G

end Lax560391.ChordalGraphs
end

-- Lax560391.ChordalIntersectionRepresentation
section
namespace Lax560391.ChordalIntersectionRepresentation

structure ChordalIntersectionRepresentation {V : Type}
    (G : SimpleGraph V) (k : ℕ) where
  factors : Fin k → SimpleGraph V
  chordal : ∀ i, Lax560391.ChordalGraphs.IsChordal (factors i)
  represents : ∀ u v, u ≠ v → (G.Adj u v ↔ ∀ i, (factors i).Adj u v)

end Lax560391.ChordalIntersectionRepresentation
end

-- Lax560391.ChordalIntersectionDimension
section
namespace Lax560391.ChordalIntersectionDimension

/-- `G` is the intersection of `k` chordal graphs on the same vertices.
The distinctness guard gives the intersection of zero graphs the complete
graph rather than a reflexive relation. -/
def HasChordalIntersectionDimensionAtMost {V : Type}
    (G : SimpleGraph V) (k : ℕ) : Prop :=
  Nonempty (Lax560391.ChordalIntersectionRepresentation.ChordalIntersectionRepresentation G k)

noncomputable def chordalIntersectionDimension
    {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasChordalIntersectionDimensionAtMost G k}

end Lax560391.ChordalIntersectionDimension
end
