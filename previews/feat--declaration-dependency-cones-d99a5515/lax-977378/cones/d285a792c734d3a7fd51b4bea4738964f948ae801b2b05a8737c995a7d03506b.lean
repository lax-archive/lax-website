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

def Stable {c n} (G : Graph c) (i : Nat) (block : Fin G.size → Fin n) : Prop :=
  ∀ a b, Compatible a block → Compatible b block →
    ∀ x y, block x = block y → same G G a b i x y

axiom refineBlocks (c d i : Nat) : ∃ N : Nat, ∀ {n : Nat} (G : Graph c), G.Bounded d →
    ∀ (block : Fin G.size → Fin n) (first last : Fin n → Fin G.size),
    (∀ j, block (first j) = j) → (∀ j, block (last j) = j) →
    (∀ j, first j = last j → ∀ x, block x = j → x = first j) →
    ∀ (Γ : Finset (Fin G.size)), (∀ j, first j ∈ Γ ∧ last j ∈ Γ) →
    Stable G i block →
    (∀ x, Function.Injective (fun u : Ball G (i+1) x => block u.val)) →
    ∃ m : Nat, ∃ next : Fin G.size → Fin m, Function.Surjective next ∧
      m ≤ Γ.card + n * N ∧
      Stable G (i+1) next ∧
      (∀ (a : LinearOrder (Fin G.size)), Compatible a next →
        ∃ P : @Partition (Fin G.size) (Fin n) a inferInstance,
          P.block = block ∧ P.first = first ∧ P.last = last) ∧
      (∀ (a : LinearOrder (Fin G.size)), Compatible a next → ∀ x y,
        next x = next y ↔ block x = block y ∧
          (x = y ∨ x ∉ Γ ∧ y ∉ Γ ∧ same G G a a (i+1) x y))

end Lax977378.Stage
end
