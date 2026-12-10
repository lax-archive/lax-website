-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Data.List.Basic
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

-- Lax977378.Threshold
section
namespace Lax977378
end Lax977378

namespace Lax977378.Threshold
end Lax977378.Threshold
end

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
namespace Lax977378.OuterContexts.same
end Lax977378.OuterContexts.same

namespace Lax977378.OuterContexts

open Lax977378.Logic

def within {c : Nat} (G : Graph c) : Nat → Fin G.size → Fin G.size → Prop
  | 0, x, y => x = y
  | i+1, x, y => within G i x y ∨ ∃ z, within G i x z ∧ G.edge z y

abbrev Ball {c : Nat} (G : Graph c) (r : Nat) (x : Fin G.size) :=
  {y : Fin G.size // within G r x y}

end Lax977378.OuterContexts
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests.TestData
end Lax977378.RecordTests.TestData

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

-- Lax977378.Catalogue
section
namespace Lax977378.Catalogue
end Lax977378.Catalogue
end

-- Lax977378.Types
section
namespace Lax977378.Types
end Lax977378.Types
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

-- Lax977378.Reservoir
section
namespace Lax977378.Reservoir
end Lax977378.Reservoir
end

-- Lax977378.ColouredTypes
section
namespace Lax977378.ColouredTypes
end Lax977378.ColouredTypes
end

-- Lax977378.CommonPalette
section
namespace Lax977378.CommonPalette
end Lax977378.CommonPalette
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
end Lax977378.CallAgreement
end

-- Lax977378.OrdinaryCalls
section
namespace Lax977378.OrdinaryCalls

open Lax977378.Logic Lax977378.OuterContexts Lax977378.LocalCalls Lax977378.TagSafety

def Covers {c} (G : Graph c) (K : Nat) (X E : Nat → Finset (Fin G.size)) : Prop :=
  ∀ j < K, ∀ u ∈ X j ∪ E (j+1), ∀ x, within G (radius (j+1)) u x → x ∈ X (j+1)

end Lax977378.OrdinaryCalls
end

-- Lax977378.LocalCover
section
namespace Lax977378.LocalCover

open Lax977378.Logic Lax977378.OuterContexts Lax977378.RecordTests Lax977378.Planting

open Lax977378.TagSafety Lax977378.OrdinaryCalls Lax977378.LocalCalls

axiom coverCalls {c q K slack} (W A B : Graph c) (mark : Finset (Fin W.size))
    (y : Fin W.size → Fin A.size) (z : Fin W.size → Fin B.size)
    (wy : Window W A (radius K+slack) mark y) (wz : Window W B (radius K+slack) mark z)
    (X E : Nat → Finset (Fin A.size)) (Y F : Nat → Finset (Fin B.size))
    (covA : Covers A K X E) (covB : Covers B K Y F)
    (markA : mark.image y = X K) (markB : mark.image z = Y K)
    (a : Fin A.size → Fin q) (b : Fin B.size → Fin q)
    (root ends : Nat → Fin A.size → Fin B.size → Prop)
    (inside : ∀ i ≤ K, ∀ u, (∃ m ∈ mark, within W (radius K) m u) →
      root i (y u) (z u) ∧ ends i (y u) (z u))
    (ordinary : ∀ i ≤ K, ∀ x ∉ X i, ∀ w ∉ Y i,
      a x = b w ∧ (∀ p, A.pred p x ↔ B.pred p w) → root i x w)
    (interior : ∀ i < K, ∀ x ∉ E (i+1), ∀ w ∉ F (i+1), ends (i+1) x w)
    (seeds : List (Request c q))
    (typesA : ∀ x ∉ X K, ∃ s ∈ seeds, Realised s A (radius K) a x)
    (typesB : ∀ w ∉ Y K, ∃ s ∈ seeds, Realised s B (radius K) b w)
    (copiesA : ∀ s ∈ seeds, ∃ x ∉ X K, Realised s A (radius K) a x)
    (copiesB : ∀ s ∈ seeds, ∃ w ∉ Y K, Realised s B (radius K) b w) :
    (∀ x, ∃ w, Calls A B root ends K x w) ∧ (∀ w, ∃ x, Calls A B root ends K x w)

end Lax977378.LocalCover
end
