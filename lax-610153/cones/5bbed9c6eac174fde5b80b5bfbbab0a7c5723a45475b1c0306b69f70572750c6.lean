-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.Ranking
section
namespace Lax610153.Ranking

structure Interval (α : Type*) where
  lo : α
  hi : α

structure Box (α : Type*) where
  x : Interval α
  y : Interval α

end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Family (n : ℕ) := Finset (Fin n)

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.AxisWindows
section
noncomputable section

namespace Lax610153.AxisWindows

open Lax610153.Definitions

variable {n : ℕ}

def consecutive (A : Family n) (key : Fin n → ℝ) (W : Family n) : Prop :=
  W ⊆ A ∧ ∀ i ∈ W, ∀ j ∈ W, ∀ k ∈ A, key i ≤ key k → key k ≤ key j → k ∈ W

def active (V : Family n) (lo hi : Fin n → ℝ) (x : ℝ) (after : Bool) : Family n :=
  V.filter fun i => lo i ≤ x ∧ if after then x < hi i else x ≤ hi i

def window (V : Family n) (key lo hi : Fin n → ℝ) (t : ℕ) (W : Family n) :=
  W.card = t ∧ ∃ x, consecutive (active V lo hi x false) key W

def windows (V : Family n) (key lo hi : Fin n → ℝ) (t : ℕ) : Finset (Family n) :=
  open scoped Classical in
  V.powerset.filter (window V key lo hi t)

end Lax610153.AxisWindows
end

-- Lax610153.ShellWindows
section
noncomputable section

namespace Lax610153.ShellWindows

open Lax610153.Definitions Lax610153.Ranking Lax610153.AxisWindows

open scoped Classical

variable {n : ℕ}

def perAxis (Q : Fin n → Box ℝ) (V : Family n) (t : ℕ) (v : Bool) : Finset (Family n) :=
  if v then windows V (fun i => (Q i).x.lo) (fun i => (Q i).y.lo) (fun i => (Q i).y.hi) t
  else windows V (fun i => (Q i).y.lo) (fun i => (Q i).x.lo) (fun i => (Q i).x.hi) t

def bad (v : Bool) (b : Fin n → Bool) (W : Family n) :=
  4 * (W.filter fun i => b i = v).card < W.card

def affected (A : Finset (Family n)) (v : Bool) (b : Fin n → Bool) : Family n :=
  (A.filter (bad v b)).biUnion id

def exceptional (Q : Fin n → Box ℝ) (V : Family n) (t : ℕ)
    (k : Fin n → ℤ) (b : Fin n → Bool) : Family n :=
  (V.image k).biUnion fun j =>
    Finset.univ.biUnion fun v =>
      affected (perAxis Q (V.filter fun i => k i = j) t v) v b

end Lax610153.ShellWindows
end
