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

abbrev Ball {c : Nat} (G : Graph c) (r : Nat) (x : Fin G.size) :=
  {y : Fin G.size // within G r x y}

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
end Lax977378.RecordTests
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

-- Lax977378.OrdinaryCalls
section
namespace Lax977378.OrdinaryCalls

open Lax977378.Logic Lax977378.OuterContexts Lax977378.LocalCalls Lax977378.TagSafety

def Covers {c} (G : Graph c) (K : Nat) (X E : Nat → Finset (Fin G.size)) : Prop :=
  ∀ j < K, ∀ u ∈ X j ∪ E (j+1), ∀ x, within G (radius (j+1)) u x → x ∈ X (j+1)

axiom untagged {c K} (A B : Graph c) (X E : Nat → Finset (Fin A.size))
    (Y F : Nat → Finset (Fin B.size)) (coverA : Covers A K X E) (coverB : Covers B K Y F)
    (colour root ends : Nat → Fin A.size → Fin B.size → Prop)
    (ordinary : ∀ j ≤ K, ∀ x ∉ X j, ∀ y ∉ Y j, colour j x y → root j x y)
    (interior : ∀ j < K, ∀ x ∉ E (j+1), ∀ y ∉ F (j+1), ends (j+1) x y) :
    ∀ j ≤ K, ∀ x ∉ X j, ∀ y ∉ Y j, Calls A B colour (fun _ _ _ => True) j x y →
      Calls A B root ends j x y

end Lax977378.OrdinaryCalls
end
