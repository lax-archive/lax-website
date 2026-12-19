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

def tree (h : ℕ) : Prop :=
  ∀ x (u v : List Bool), u.length ≤ 16*h → v.length ≤ 16*h →
    S.label (S.go x u) = S.label (S.go x v) → u = v

end System

end Lax983985.Positions

end
end

-- Lax983985.ReturnTree
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.ReturnTree

open Positions

variable {X C : Type} (S : System X C)

def near (x y : X) :=
  x ≠ y ∧ ((∃ b, S.turn b x = y) ∨ ∃ b c, S.turn c (S.turn b x) = y)

inductive Trip : X → List X → X → Prop
  | one (x : X) : Trip x [x] (S.link x)
  | more {x y z : X} {l : List X} :
      near S (S.link x) y → Trip y l z → Trip x (x::l) z

def avoids (m : ℕ) :=
  ∀ x (l : List X) y, Trip S x l y → l.length ≤ m →
    (l.map fun a => ({a,S.link a} : Finset X)).Nodup → S.label x ≠ S.label y

def distinctTurns :=
  (∀ x b, S.turn b x ≠ x) ∧ ∀ x, Function.Injective (fun b => S.turn b x)

axiom tree_of_no_returns :
    ∀ (X C : Type) (S : Positions.System X C) (h : ℕ),
      distinctTurns S → avoids S (32*h) → S.tree h

end Lax983985.ReturnTree

end
end
