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

-- Lax977378.TagSafety
section
namespace Lax977378.TagSafety
end Lax977378.TagSafety

namespace Lax977378.TagSafety.radius
end Lax977378.TagSafety.radius
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests
end Lax977378.RecordTests

namespace Lax977378.RecordTests.Pointed
end Lax977378.RecordTests.Pointed

namespace Lax977378.RecordTests.TestData
end Lax977378.RecordTests.TestData
end

-- Lax977378.Window
section
namespace Lax977378.Window
end Lax977378.Window
end

-- Lax977378.WindowMap
section
namespace Lax977378.WindowMap
end Lax977378.WindowMap
end

-- Lax977378.LocalCalls
section
namespace Lax977378.LocalCalls

open Lax977378.Logic Lax977378.OuterContexts Lax977378.RecordTests Lax977378.TagSafety

def Calls {c} (A B : Graph c)
    (root ends : Nat → Fin A.size → Fin B.size → Prop) :
    Nat → Fin A.size → Fin B.size → Prop
  | 0,x,y => root 0 x y
  | i+1,x,y => root (i+1) x y ∧ ∃ h : Ball A (i+1) x ≃ Ball B (i+1) y,
    (∀ v, v.val = x ↔ (h v).val = y) ∧
    (∀ v w, A.edge v.val w.val ↔ B.edge (h v).val (h w).val) ∧
    ∀ v, ends (i+1) v.val (h v).val ∧ Calls A B root ends i v.val (h v).val

end Lax977378.LocalCalls
end

-- Lax977378.CallAgreement
section
namespace Lax977378.CallAgreement

open Lax977378.Logic Lax977378.LocalCalls

def agrees {c} (A B : Graph c)
    (ra ea : Nat → Fin A.size → Nat) (rb eb : Nat → Fin B.size → Nat) :=
  Calls A B (fun j x y => ra j x = rb j y) (fun j x y => ea j x = eb j y)

end Lax977378.CallAgreement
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
end Lax977378.Transport
end

-- Lax977378.RunReplay
section
namespace Lax977378.RunReplay

open Lax977378.Logic Lax977378.Blocks Lax977378.OuterContexts Lax977378.Stage

open Lax977378.CallAgreement

axiom runReplay {c d K} (A B : Graph c) (ha : A.Bounded d) (hb : B.Bounded d)
    (a : LinearOrder (Fin A.size)) (n : Nat → Nat)
    (P : (j : Nat) → @Partition (Fin A.size) (Fin (n j)) a inferInstance)
    (ra ea : Nat → Fin A.size → Nat) (rb eb : Nat → Fin B.size → Nat)
    (rep : Fin B.size → Fin A.size)
    (matched : ∀ z, agrees A B ra ea rb eb K (rep z) z)
    (hit : ∀ j ≤ K, Function.Surjective ((P j).block ∘ rep))
    (base : ∀ x z, (P 0).block x = (P 0).block (rep z) → ∀ p, A.pred p x ↔ B.pred p z)
    (names : ∀ j ≤ K, ∀ x y, agrees A A ra ea ra ea j x y → (P j).block x = (P j).block y)
    (hom : ∀ j ≤ K, ∀ x y, (P j).block x = (P j).block y → same A A a a j x y)
    (parent : ∀ j < K, ∀ x y, (P (j+1)).block x = (P (j+1)).block y → (P j).block x = (P j).block y)
    (ends : ∀ j < K, ∀ t, ∀ e ∈ [(P j).first t,(P j).last t],
      (∀ x, (P (j+1)).block x = (P (j+1)).block e → x = e) ∧ ∃! z, rep z = e)
    (separated : ∀ j < K, ∀ x, Function.Injective (fun v : Ball A (j+1) x => (P j).block v.val))
    (roles : ∀ j < K, ∀ x z, ea (j+1) x = eb (j+1) z →
      (x = (P j).first ((P j).block x) ↔ rep z = (P j).first ((P j).block (rep z))) ∧
      (x = (P j).last ((P j).block x) ↔ rep z = (P j).last ((P j).block (rep z)))) :
    ∀ j ≤ K, ∀ (b : LinearOrder (Fin B.size)), Compatible b ((P j).block ∘ rep) →
      (∀ x z, (P j).block x = (P j).block (rep z) → same A B a b j x z) ∧
      spectrumAgrees A B a b j

end Lax977378.RunReplay
end
