-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.Basic
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic

structure Graph (c : Nat) where
  size : Nat
  edge : Fin size → Fin size → Prop
  symm : ∀ x y, edge x y → edge y x
  loopless : ∀ x, ¬ edge x x
  pred : Fin c → Fin size → Prop

def Graph.Bounded {c : Nat} (G : Graph c) (d : Nat) : Prop :=
  ∀ x, ∃ neighbours : List (Fin G.size), neighbours.Nodup ∧
    neighbours.length ≤ d ∧ ∀ y, y ∈ neighbours ↔ G.edge x y

end Lax977378.Logic
end

-- Lax977378.OuterContexts
section
namespace Lax977378.OuterContexts

open Lax977378.Logic

def within {c : Nat} (G : Graph c) : Nat → Fin G.size → Fin G.size → Prop
  | 0, x, y => x = y
  | i+1, x, y => within G i x y ∨ ∃ z, within G i x z ∧ G.edge z y

abbrev Ball {c : Nat} (G : Graph c) (r : Nat) (x : Fin G.size) :=
  {y : Fin G.size // within G r x y}

def same {c : Nat} (A B : Graph c) (a : LinearOrder (Fin A.size))
    (b : LinearOrder (Fin B.size)) : Nat → Fin A.size → Fin B.size → Prop
  | 0, x, y => ∀ p, A.pred p x ↔ B.pred p y
  | i+1, x, y =>
    ∃ h : Ball A (i+1) x ≃ Ball B (i+1) y,
      (∀ u, u.val = x ↔ (h u).val = y) ∧
      (∀ u v, A.edge u.val v.val ↔ B.edge (h u).val (h v).val) ∧
      (∀ u v, a.lt u.val v.val ↔ b.lt (h u).val (h v).val) ∧
      (∀ u, same A B a b i u.val (h u).val) ∧
      let matched := fun (z : Fin A.size) (w : Fin B.size) =>
        same A B a b i z w ∧ ∀ u,
          (a.lt z u.val ↔ b.lt w (h u).val) ∧ (a.lt u.val z ↔ b.lt (h u).val w)
      (∀ z, ∃ w, matched z w) ∧ (∀ w, ∃ z, matched z w)

def spectrumAgrees {c : Nat} (A B : Graph c) (a : LinearOrder (Fin A.size))
    (b : LinearOrder (Fin B.size)) (i : Nat) : Prop :=
  (∀ x, ∃ y, same A B a b i x y) ∧ (∀ y, ∃ x, same A B a b i x y)

end Lax977378.OuterContexts
end

-- Lax977378.TagSafety
section
namespace Lax977378.TagSafety

open Lax977378.Logic Lax977378.OuterContexts

def radius : Nat → Nat
  | 0 => 0
  | i+1 => radius i + (i+1)

end Lax977378.TagSafety
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests

open Lax977378.Logic Lax977378.OuterContexts

def Diagram {c : Nat} (W G : Graph c) (y : Fin W.size → Fin G.size) : Prop :=
  Function.Injective y ∧ (∀ i j, W.edge i j ↔ G.edge (y i) (y j)) ∧
    ∀ p i, W.pred p i ↔ G.pred p (y i)

def Window {c : Nat} (W G : Graph c) (r : Nat) (marked : Finset (Fin W.size))
    (y : Fin W.size → Fin G.size) : Prop :=
  Diagram W G y ∧ ∀ x, (∃ i, y i = x) ↔ ∃ i ∈ marked, within G r (y i) x

structure Pointed (c : Nat) where
  pattern : Graph c
  center : Fin pattern.size

end Lax977378.RecordTests
end

-- Lax977378.Blocks
section
namespace Lax977378.Blocks

structure Partition (V I : Type) [LinearOrder V] [LinearOrder I] where
  block : V → I
  monotone : Monotone block
  first : I → V
  last : I → V
  first_mem : ∀ i, block (first i) = i
  last_mem : ∀ i, block (last i) = i
  first_le : ∀ v, first (block v) ≤ v
  le_last : ∀ v, v ≤ last (block v)

end Lax977378.Blocks
end

-- Lax977378.CountParameters
section
namespace Lax977378.CountParameters
end Lax977378.CountParameters
end

-- Lax977378.Planting
section
namespace Lax977378.Planting

open Lax977378.Logic Lax977378.OuterContexts Lax977378.RecordTests Lax977378.CountParameters

structure Request (c q : Nat) where
  type : Pointed c
  paint : Fin type.pattern.size → Fin q
  inj : Function.Injective paint

def Realised {c q} (s : Request c q) (G : Graph c) (r : Nat) (k : Fin G.size → Fin q)
    (x : Fin G.size) : Prop :=
  ∃ y, Window s.type.pattern G r {s.type.center} y ∧ y s.type.center = x ∧
    ∀ i, k (y i) = s.paint i

end Lax977378.Planting
end

-- Lax977378.SourceRun
section
namespace Lax977378.SourceRun
end Lax977378.SourceRun
end

-- Lax977378.SourceTables
section
namespace Lax977378.SourceTables

open Lax977378.Logic Lax977378.OuterContexts Lax977378.Blocks Lax977378.SourceRun Lax977378.TagSafety

structure Table {c} (G : Graph c) (a : LinearOrder (Fin G.size)) where
  n : Nat
  part : @Partition (Fin G.size) (Fin n) a inferInstance
  exceptions : Finset (Fin G.size)

def Follows {c G a} (j : Nat) (P Q : @Table c G a) : Prop :=
  (∀ x, x ∈ Q.exceptions ↔ ∃ z, (z ∈ P.exceptions ∨ (∃ t, P.part.first t = z) ∨
    ∃ t, P.part.last t = z) ∧ within G (radius (j+1)) z x) ∧
  (∀ x y, Q.part.block x = Q.part.block y ↔ P.part.block x = P.part.block y ∧
    (x = y ∨ x ∉ Q.exceptions ∧ y ∉ Q.exceptions ∧ same G G a a (j+1) x y))

end Lax977378.SourceTables
end

-- Lax977378.TargetOrder
section
namespace Lax977378.TargetOrder

open Lax977378.Logic Lax977378.OuterContexts Lax977378.RecordTests Lax977378.Planting

open Lax977378.SourceTables Lax977378.TagSafety

axiom targetOrder {c d K q p} (W A B : Graph c) (ha : A.Bounded d) (hb : B.Bounded d)
    (a : LinearOrder (Fin A.size)) (T : Nat → Table A a)
    (next : ∀ j < K, Follows j (T j) (T (j+1)))
    (κ : Fin A.size → Fin q) (kB : Fin B.size → Fin q)
    (base : ∀ x y, (T 0).part.block x = (T 0).part.block y ↔ x = y ∨
      x ∉ (T 0).exceptions ∧ y ∉ (T 0).exceptions ∧ κ x = κ y ∧ ∀ i, A.pred i x ↔ A.pred i y)
    (sep : ∀ x, Function.Injective (fun u : Ball A K x => (T 0).part.block u.val))
    (mark : Finset (Fin W.size)) (y : Fin W.size → Fin A.size) (z : Fin W.size → Fin B.size)
    (wy : Window W A (radius K+p) mark y) (wz : Window W B (radius K+p) mark z)
    (named : mark.image y = (T K).exceptions)
    (col : ∀ j, (∃ m ∈ mark, within W (radius K) m j) → κ (y j) = kB (z j))
    (seeds : List (Request c q))
    (typesA : ∀ x ∉ (T K).exceptions, ∃ s ∈ seeds, Realised s A (radius K) κ x)
    (typesB : ∀ w ∉ mark.image z, ∃ s ∈ seeds, Realised s B (radius K) kB w)
    (copiesA : ∀ s ∈ seeds, ∃ x ∉ (T K).exceptions, Realised s A (radius K) κ x)
    (copiesB : ∀ s ∈ seeds, ∃ w ∉ mark.image z, Realised s B (radius K) kB w) :
    ∃ b, spectrumAgrees A B a b K

end Lax977378.TargetOrder
end
