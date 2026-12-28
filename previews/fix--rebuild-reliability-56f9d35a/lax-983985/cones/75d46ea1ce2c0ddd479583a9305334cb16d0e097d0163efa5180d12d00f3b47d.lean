-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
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

def hits (h : ℕ) : Prop :=
  ∀ x, ∃ l : List Bool, l.length = h ∧ ¬ S.unmarked x l

def short [Fintype X] (h : ℕ) :=
  ∀ c, (univ.filter fun x => S.label x = c).card ≤ 2^h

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

end Lax983985.ReturnTree

end
end

-- Lax983985.PathCover
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.PathCover

variable {V X C : Type}

def need (U Q : Set V) (x : V) : ℕ := if x ∈ U then 2 else if x ∈ Q then 1 else 0

structure Forest (G : SimpleGraph V) (U Q : Set V) where
  paths : SimpleGraph V
  sub : paths ≤ G
  degree : ∀ x, (paths.neighborSet x).ncard = need U Q x
  acyclic : paths.IsAcyclic

structure Layout (S : Positions.System X C) (G : SimpleGraph V) (U Q : Set V) where
  pos : X ↪ V
  inside : ∀ x, pos x ∈ U
  disjoint : Disjoint U Q
  links : Forest G (U \ Set.range pos) (Q ∪ Set.range pos)
  cycle : ∀ x b, G.Adj (pos x) (pos (S.turn b x))
  free : ∀ x b, ¬links.paths.Adj (pos x) (pos (S.turn b x))
  cut : ∀ x, S.mark x → ∃ y ∈ Q, links.paths.Reachable (pos x) y
  whole : ∀ x, ¬S.mark x → links.paths.Reachable (pos x) (pos (S.link x))

axiom open_cycles :
    ∀ (X C V : Type) [Fintype X] [Fintype C] [Fintype V]
      (S : Positions.System X C) (G : SimpleGraph V) (U Q : Set V),
      Layout S G U Q → ∀ h : ℕ, 8 ≤ h → S.hits h →
      ReturnTree.distinctTurns S → ReturnTree.avoids S (32*h) → S.short h →
      Nonempty (Forest G U Q)

end Lax983985.PathCover

end
end
