-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Nodup

-- Lax983985.Positions
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Positions

structure System (X C : Type) where
  label : X → C
  link : X → X
  back : Function.Involutive link
  turn : Bool → X → X
  undo : ∀ b, Function.Involutive (turn b)
  stay : ∀ b x, label (turn b x) = label x
  mark : X → Prop
  same : ∀ x, mark (link x) ↔ mark x

namespace System

variable {X C : Type} (S : System X C)

def step (x : X) (b : Bool) := S.link (S.turn b x)

def go (x : X) : List Bool → X
  | [] => x
  | b :: l => go (S.step x b) l

def unmarked (x : X) : List Bool → Prop
  | [] => True
  | b :: l => ¬S.mark (S.step x b) ∧ unmarked (S.step x b) l

def tree (h : ℕ) : Prop :=
  ∀ x (u v : List Bool), u.length ≤ 16*h → v.length ≤ 16*h →
    S.label (S.go x u) = S.label (S.go x v) → u = v

def hits (h : ℕ) : Prop :=
  ∀ x, ∃ l : List Bool, l.length = h ∧ ¬ S.unmarked x l

def short [Fintype X] (h : ℕ) :=
  ∀ c, (univ.filter fun x => S.label x = c).card ≤ 2^h

def labels (x : X) : List Bool → List C
  | [] => []
  | b :: l => S.label x :: labels (S.step x b) l

def follows (x : X) : List Bool → (C → Bool) → Prop
  | [], _ => True
  | b :: l, z => z (S.label x) = b ∧ follows (S.step x b) l z

def clear (z : C → Bool) :=
  ∀ x l, S.unmarked x l → S.follows x l z → (S.labels x l).Nodup

end System

end Lax983985.Positions

end
end

-- Lax983985.Alternating
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Alternating

axiom choose :
    ∀ (X C : Type) [Fintype X] [Fintype C] (S : Positions.System X C) (h : ℕ),
      8 ≤ h → S.hits h → S.tree h → S.short h → ∃ z : C → Bool, S.clear z

end Lax983985.Alternating

end
end
