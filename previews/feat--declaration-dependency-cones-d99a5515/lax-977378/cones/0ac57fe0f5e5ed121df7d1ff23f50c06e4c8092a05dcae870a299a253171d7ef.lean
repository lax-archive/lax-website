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

-- Lax977378.Transport
section
namespace Lax977378.Transport

open Lax977378.Logic Lax977378.Blocks Lax977378.OuterContexts Lax977378.Stage

axiom transport {c d n m i} (A B : Graph c) (ha : A.Bounded d) (hb : B.Bounded d)
    (a : LinearOrder (Fin A.size))
    (P : @Partition (Fin A.size) (Fin n) a inferInstance)
    (C : @Partition (Fin A.size) (Fin m) a inferInstance)
    (hom : ∀ x y, C.block x = C.block y → same A A a a (i+1) x y)
    (parent : ∀ x y, C.block x = C.block y → P.block x = P.block y)
    (singleF : ∀ x j, C.block x = C.block (P.first j) → x = P.first j)
    (singleL : ∀ x j, C.block x = C.block (P.last j) → x = P.last j)
    (rep : Fin B.size → Fin A.size) (hit : Function.Surjective (C.block ∘ rep))
    (f l : Fin n → Fin B.size) (rf : ∀ j, rep (f j) = P.first j)
    (rl : ∀ j, rep (l j) = P.last j)
    (uf : ∀ j z, rep z = P.first j → z = f j)
    (ul : ∀ j z, rep z = P.last j → z = l j)
    (lower : ∀ (b : LinearOrder (Fin B.size)), Compatible b (P.block ∘ rep) →
      ∀ x z, P.block x = P.block (rep z) → same A B a b i x z)
    (balls : ∀ z, ∃ h : Ball A (i+1) (rep z) ≃ Ball B (i+1) z,
      (∀ u, u.val = rep z ↔ (h u).val = z) ∧
      (∀ u v, A.edge u.val v.val ↔ B.edge (h u).val (h v).val) ∧
      Function.Injective (fun u : Ball A (i+1) (rep z) => P.block u.val) ∧
      (∀ u, P.block u.val = P.block (rep (h u).val)) ∧
      (∀ u, u.val = P.first (P.block u.val) ↔ (h u).val = f (P.block (rep (h u).val))) ∧
      (∀ u, u.val = P.last (P.block u.val) ↔ (h u).val = l (P.block (rep (h u).val)))) :
    ∀ (b : LinearOrder (Fin B.size)), Compatible b (C.block ∘ rep) →
      (∃ Q : @Partition (Fin B.size) (Fin n) b inferInstance,
        Q.block = P.block ∘ rep ∧ Q.first = f ∧ Q.last = l) ∧
      (∀ x z, C.block x = C.block (rep z) → same A B a b (i+1) x z) ∧
      spectrumAgrees A B a b (i+1)

end Lax977378.Transport
end
