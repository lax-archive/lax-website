-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic.Formula
end Lax977378.Logic.Formula

namespace Lax977378.Logic.Legal
end Lax977378.Logic.Legal

namespace Lax977378.Logic.Plain
end Lax977378.Logic.Plain

namespace Lax977378.Logic.rank
end Lax977378.Logic.rank

namespace Lax977378.Logic.Formula.disj
end Lax977378.Logic.Formula.disj

namespace Lax977378.Logic.Formula.edge
end Lax977378.Logic.Formula.edge

namespace Lax977378.Logic.Formula.eq
end Lax977378.Logic.Formula.eq

namespace Lax977378.Logic.Formula.ex
end Lax977378.Logic.Formula.ex

namespace Lax977378.Logic.Formula.lt
end Lax977378.Logic.Formula.lt

namespace Lax977378.Logic.Formula.neg
end Lax977378.Logic.Formula.neg

namespace Lax977378.Logic.Formula.pred
end Lax977378.Logic.Formula.pred

namespace Lax977378.Logic

structure Graph (c : Nat) where
  size : Nat
  edge : Fin size → Fin size → Prop
  symm : ∀ x y, edge x y → edge y x
  loopless : ∀ x, ¬ edge x x
  pred : Fin c → Fin size → Prop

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

end Lax977378.OuterContexts
end

-- Lax977378.ContextLabels
section
namespace Lax977378.ContextLabels
end Lax977378.ContextLabels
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

-- Lax977378.Endpoints
section
namespace Lax977378.Endpoints
end Lax977378.Endpoints
end

-- Lax977378.Refinement
section
namespace Lax977378.Refinement
end Lax977378.Refinement
end

-- Lax977378.Stage
section
namespace Lax977378.Stage

open Lax977378.Logic Lax977378.OuterContexts Lax977378.Blocks

def Compatible {v n} (a : LinearOrder (Fin v)) (block : Fin v → Fin n) : Prop :=
  ∀ x y, a.le x y → block x ≤ block y

end Lax977378.Stage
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

-- Lax977378.SourceRun
section
namespace Lax977378.SourceRun.limit
end Lax977378.SourceRun.limit

namespace Lax977378.SourceRun

open Lax977378.Logic Lax977378.OuterContexts Lax977378.Blocks Lax977378.Stage Lax977378.TagSafety

structure Layer {c : Nat} (G : Graph c) where
  n : Nat
  row : Fin G.size → Fin n
  exceptions : Finset (Fin G.size)

def History {c} (G : Graph c) (initial : Layer G) : Nat → Layer G → Prop
  | 0, L => L = initial
  | j+1, L => ∃ H : Layer G, History G initial j H ∧
    ∃ f l : Fin H.n → Fin G.size,
      (∀ x, x ∈ L.exceptions ↔ ∃ z, (z ∈ H.exceptions ∨ (∃ t, f t = z) ∨ ∃ t, l t = z) ∧
        within G (radius (j+1)) z x) ∧
      (∀ (a : LinearOrder (Fin G.size)), Compatible a L.row →
        ∃ P : @Partition (Fin G.size) (Fin H.n) a inferInstance,
          P.block = H.row ∧ P.first = f ∧ P.last = l) ∧
      (∀ (a : LinearOrder (Fin G.size)), Compatible a L.row → ∀ x y,
        L.row x = L.row y ↔ H.row x = H.row y ∧
          (x = y ∨ x ∉ L.exceptions ∧ y ∉ L.exceptions ∧ same G G a a (j+1) x y))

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

def Table.layer {c G a} (T : @Table c G a) : Layer G := ⟨T.n,T.part.block,T.exceptions⟩

def Follows {c G a} (j : Nat) (P Q : @Table c G a) : Prop :=
  (∀ x, x ∈ Q.exceptions ↔ ∃ z, (z ∈ P.exceptions ∨ (∃ t, P.part.first t = z) ∨
    ∃ t, P.part.last t = z) ∧ within G (radius (j+1)) z x) ∧
  (∀ x y, Q.part.block x = Q.part.block y ↔ P.part.block x = P.part.block y ∧
    (x = y ∨ x ∉ Q.exceptions ∧ y ∉ Q.exceptions ∧ same G G a a (j+1) x y))

axiom sourceTables {c K} (G : Graph c) (I L : Layer G) (hist : History G I K L)
    (onto : Function.Surjective L.row) :
    ∃ (a : LinearOrder (Fin G.size)) (T : Nat → Table G a),
      (T 0).layer = I ∧ (T K).layer = L ∧ ∀ j < K, Follows j (T j) (T (j+1))

end Lax977378.SourceTables
end
