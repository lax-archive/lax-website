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

-- Lax783278.ArcKayles
section
namespace Lax783278.ArcKayles
end Lax783278.ArcKayles
end

-- Lax783278.Grundy
section
namespace Lax783278.Grundy

open ArcKayles

/-- The least natural number not in the finite set `S`. -/
noncomputable def mex (S : Finset ℕ) : ℕ := sInf {n : ℕ | n ∉ S}

end Lax783278.Grundy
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

abbrev Edge (n : ℕ) := Fin n × Fin n

noncomputable def moves (G : Input) (v : Fin G.n) (seen : Finset (Fin G.n)) :
    Finset (Edge G.n) :=
  Finset.univ.filter fun e => e.1 = v ∧ G.arc e.1 e.2 ∧ e.2 ∉ seen

def WinningAfter (G : Input) : ℕ → Fin G.n → Finset (Fin G.n) → Prop
  | 0, _, _ => False
  | rounds + 1, v, seen =>
      ∃ e ∈ moves G v seen, ¬ WinningAfter G rounds e.2 (insert e.2 seen)

/-- Every outgoing branch carries its chosen arc. The children are indexed
by legal moves, so no arbitrary ordering of siblings enters tree equality. -/
inductive Tree (n : ℕ) where
  | leaf
  | node (moves : Finset (Edge n)) (child : (e : Edge n) → e ∈ moves → Tree n)

/-- A terminal node is always a leaf, regardless of unused rounds. -/
def Tree.branch {n : ℕ} (moves : Finset (Edge n)) (child : Edge n → Tree n) : Tree n :=
  if moves = ∅ then .leaf else .node moves (fun e _ => child e)

noncomputable def treeAfter (G : Input) : ℕ → Fin G.n → Finset (Fin G.n) → Tree G.n
  | 0, _, _ => .leaf
  | rounds + 1, v, seen =>
      Tree.branch (moves G v seen) fun e => treeAfter G rounds e.2 (insert e.2 seen)

noncomputable def tree (G : Input) : Tree G.n :=
  treeAfter G G.n G.start {G.start}

/-- At each branching node take the mex of all child values. -/
noncomputable def Tree.value {n : ℕ} : Tree n → ℕ :=
  Tree.rec (motive := fun _ => ℕ) 0 (fun labels _ childValues =>
    Lax783278.Grundy.mex (labels.attach.image fun e => childValues e.val e.property))

noncomputable def value (G : Input) : ℕ :=
  Tree.value (tree G)

end Lax366914.Geography
end
