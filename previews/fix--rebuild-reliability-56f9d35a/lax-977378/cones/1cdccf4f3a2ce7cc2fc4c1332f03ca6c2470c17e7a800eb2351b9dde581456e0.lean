-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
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

end Lax977378.RecordTests
end

-- Lax977378.LocalCalls
section
namespace Lax977378.LocalCalls
end Lax977378.LocalCalls
end

-- Lax977378.OrdinaryCalls
section
namespace Lax977378.OrdinaryCalls

open Lax977378.Logic Lax977378.OuterContexts Lax977378.LocalCalls Lax977378.TagSafety

def Covers {c} (G : Graph c) (K : Nat) (X E : Nat → Finset (Fin G.size)) : Prop :=
  ∀ j < K, ∀ u ∈ X j ∪ E (j+1), ∀ x, within G (radius (j+1)) u x → x ∈ X (j+1)

end Lax977378.OrdinaryCalls
end

-- Lax977378.MarkedSets
section
namespace Lax977378.MarkedSets

open Lax977378.Logic Lax977378.RecordTests Lax977378.OrdinaryCalls Lax977378.TagSafety

noncomputable def moved {c} {W A B : Graph c} (y : Fin W.size → Fin A.size)
    (z : Fin W.size → Fin B.size) (S : Finset (Fin A.size)) : Finset (Fin B.size) := by
  classical exact (Finset.univ.filter (fun j => y j ∈ S)).image z

axiom moveStages {c K R} (W A B : Graph c) (mark : Finset (Fin W.size))
    (y : Fin W.size → Fin A.size) (z : Fin W.size → Fin B.size)
    (wy : Window W A R mark y) (wz : Window W B R mark z)
    (X E : Nat → Finset (Fin A.size)) (covers : Covers A K X E)
    (named : ∀ j < K, X j ∪ E (j+1) ⊆ mark.image y)
    (size : ∀ j < K, radius (j+1) ≤ R) :
    Covers B K (fun j => moved y z (X j)) (fun j => moved y z (E j))

end Lax977378.MarkedSets
end
