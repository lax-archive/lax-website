-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sum

-- Lax183560.PathDecomposition
section
namespace Lax183560.PathDecomposition

/-- A path decomposition indexed by a finite linear order. -/
structure PathDecomposition {V : Type} (G : SimpleGraph V) where
  length : ℕ
  bag : Fin length → Finset V
  vertex_mem_bag : ∀ v : V, ∃ i, v ∈ bag i
  edge_mem_bag : ∀ ⦃u v : V⦄, G.Adj u v →
    ∃ i, u ∈ bag i ∧ v ∈ bag i
  bag_indices_interval : ∀ v : V, ∀ i j l : Fin length,
    (i ≤ j ∧ j ≤ l ∧ v ∈ bag i ∧ v ∈ bag l) → v ∈ bag j

end Lax183560.PathDecomposition
end

-- Lax833301.Schedules
section
namespace Lax833301.Schedules.Template.Good
end Lax833301.Schedules.Template.Good

namespace Lax833301.Schedules

abbrev Kind := Fin 7

structure Template where
  Fixed : Type
  Probe : Type
  Blocker : Type
  [fixedFinite : Fintype Fixed]
  [probeFinite : Fintype Probe]
  [blockerFinite : Fintype Blocker]
  entry : Fixed
  exit : Fixed
  collector : Fixed
  opening : Blocker → Fixed
  closing : Blocker → Fixed
  color : Blocker → Kind
  test : Probe → Kind
  arc : Fixed ⊕ Probe → Fixed ⊕ Probe → Prop

attribute [instance] Template.fixedFinite Template.probeFinite Template.blockerFinite

abbrev Template.Event (T : Template) := T.Fixed ⊕ T.Probe

end Lax833301.Schedules
end

-- Lax833301.Expansion
section
namespace Lax833301.Expansion.Legal
end Lax833301.Expansion.Legal

namespace Lax833301.Expansion.load
end Lax833301.Expansion.load

namespace Lax833301.Expansion

open Schedules

def Event (T : Template) : ℕ → Type
  | 0 => Bool
  | d+1 => T.Fixed ⊕ (T.Probe × Event T d)

def Interval (T : Template) : ℕ → Type
  | 0 => Unit
  | d+1 => T.Blocker ⊕ (T.Probe × Interval T d)

def Coord : ℕ → Type
  | 0 => Unit
  | d+1 => Kind × Coord d

noncomputable instance eventFinite (T : Template) (d : ℕ) : Fintype (Event T d) := by
  induction d with
  | zero => exact inferInstanceAs (Fintype Bool)
  | succ d ih => exact inferInstanceAs (Fintype (T.Fixed ⊕ (T.Probe × Event T d)))

noncomputable instance intervalFinite (T : Template) (d : ℕ) : Fintype (Interval T d) := by
  induction d with
  | zero => exact inferInstanceAs (Fintype Unit)
  | succ d ih => exact inferInstanceAs (Fintype (T.Blocker ⊕ (T.Probe × Interval T d)))

instance coordFinite (d : ℕ) : Fintype (Coord d) := by
  induction d with
  | zero => exact inferInstanceAs (Fintype Unit)
  | succ d ih => exact inferInstanceAs (Fintype (Kind × Coord d))

def terminal (T : Template) : (d : ℕ) → Bool → Event T d
  | 0, endPoint => endPoint
  | _+1, endPoint => Sum.inl (if endPoint then T.exit else T.entry)

def endpoint (T : Template) : (d : ℕ) → Interval T d → Bool → Event T d
  | 0, _, e => e
  | _+1, .inl i, e => Sum.inl (if e then T.closing i else T.opening i)
  | d+1, .inr (p,i), e => Sum.inr (p, endpoint T d i e)

def uses (T : Template) : (d : ℕ) → Interval T d → Coord d → Prop
  | 0, _, _ => True
  | _+1, .inl i, (r,_) => T.color i = r
  | d+1, .inr (p,i), (r,q) => T.test p = r ∧ uses T d i q

def port (T : Template) (d : ℕ) (e : T.Event) (last : Bool) : Event T (d+1) :=
  match e with
  | .inl v => Sum.inl v
  | .inr p => Sum.inr (p, terminal T d last)

def arc (T : Template) : (d : ℕ) → Event T d → Event T d → Prop
  | 0, a, b => a = false ∧ b = true
  | d+1, a, b =>
    (∃ u v, T.arc u v ∧ a = port T d u true ∧ b = port T d v false) ∨
    ∃ p x y, arc T d x y ∧ a = Sum.inr (p,x) ∧ b = Sum.inr (p,y)

end Lax833301.Expansion
end

-- Lax833301.Realization
section
namespace Lax833301.Realization

open Schedules Expansion

abbrev Bits (t : ℕ) := Fin t → Bool

abbrev Group (t : ℕ) := Fin t × Fin t

abbrev Node (T : Template) (d : ℕ) := Event T d ⊕ Interval T d

abbrev Vertex (T : Template) (d t : ℕ) :=
  (Node T d × Fin t × Bits t) ⊕ (Coord d × Fin t) ⊕ (Interval T d × Group t × Bits t)

def nodeArc {T : Template} {d : ℕ} : Node T d → Node T d → Prop
  | .inl u, .inl v => arc T d u v
  | .inl u, .inr i => u = endpoint T d i true
  | _, _ => False

def code {t : ℕ} (k : Group t) (j : Fin t) : Bool :=
  (k.1.val * t + k.2.val + 1).testBit j.val

def edge {T : Template} {d t : ℕ} : Vertex T d t → Vertex T d t → Prop
  | .inl (u,j,_), .inl (v,_,x) => nodeArc u v ∧ x j = true
  | .inr (.inr (i,k,_)), .inl (.inl v,_,y) => v = endpoint T d i false ∧ y k.1 = true
  | .inr (.inr (i,k,_)), .inl (.inr i',j,_) => i = i' ∧ code k j = true
  | .inr (.inr (i,_,x)), .inr (.inl (q,j)) => uses T d i q ∧ x j = true
  | _, _ => False

def graph (T : Template) (d t : ℕ) : SimpleGraph (Vertex T d t) :=
  SimpleGraph.fromRel edge

end Lax833301.Realization
end

-- Lax833301.PathBags
section
namespace Lax833301.PathBags

open Schedules Expansion Realization Lax183560.PathDecomposition

def skeleton (T : Template) (d : ℕ) := SimpleGraph.fromRel fun u v =>
  arc T d u v ∨ ∃ i, u = endpoint T d i false ∧ v = endpoint T d i true

def near {T : Template} {d : ℕ} (S : Finset (Event T d)) (i : Interval T d) : Prop :=
  endpoint T d i false ∈ S ∨ endpoint T d i true ∈ S

def occurs {T : Template} {d t : ℕ} (S : Finset (Event T d)) : Vertex T d t → Prop
  | .inl (.inl v,_,_) => v ∈ S
  | .inl (.inr i,_,_) => near S i
  | .inr (.inl _) => True
  | .inr (.inr (i,_,_)) => near S i

noncomputable def bag {T : Template} {d t : ℕ} (S : Finset (Event T d)) :
    Finset (Vertex T d t) := by classical exact Finset.univ.filter (occurs S)

axiom lift {T : Template} {d t : ℕ} (D : PathDecomposition (skeleton T d))
    (meet : ∀ i, ∃ j, endpoint T d i false ∈ D.bag j ∧ endpoint T d i true ∈ D.bag j) :
  ∃ P : PathDecomposition (graph T d t),
    ∃ e : Fin D.length ≃o Fin P.length, ∀ j, P.bag (e j) = bag (D.bag j)

end Lax833301.PathBags
end
