-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Sum

-- Lax833301.Schedules
section
namespace Lax833301.Schedules.Template.Good
end Lax833301.Schedules.Template.Good

namespace Lax833301.Schedules

abbrev Kind := Fin 7

structure Template where
  Fixed : Type
  Probe : Type
  Blocker : Type
  [fixedFinite : Fintype Fixed]
  [probeFinite : Fintype Probe]
  [blockerFinite : Fintype Blocker]
  entry : Fixed
  exit : Fixed
  collector : Fixed
  opening : Blocker → Fixed
  closing : Blocker → Fixed
  color : Blocker → Kind
  test : Probe → Kind
  arc : Fixed ⊕ Probe → Fixed ⊕ Probe → Prop

attribute [instance] Template.fixedFinite Template.probeFinite Template.blockerFinite

abbrev Template.Event (T : Template) := T.Fixed ⊕ T.Probe

end Lax833301.Schedules
end

-- Lax833301.Expansion
section
namespace Lax833301.Expansion.Legal
end Lax833301.Expansion.Legal

namespace Lax833301.Expansion.load
end Lax833301.Expansion.load

namespace Lax833301.Expansion.uses
end Lax833301.Expansion.uses

namespace Lax833301.Expansion

open Schedules

def Event (T : Template) : ℕ → Type
  | 0 => Bool
  | d+1 => T.Fixed ⊕ (T.Probe × Event T d)

def Interval (T : Template) : ℕ → Type
  | 0 => Unit
  | d+1 => T.Blocker ⊕ (T.Probe × Interval T d)

def terminal (T : Template) : (d : ℕ) → Bool → Event T d
  | 0, endPoint => endPoint
  | _+1, endPoint => Sum.inl (if endPoint then T.exit else T.entry)

def endpoint (T : Template) : (d : ℕ) → Interval T d → Bool → Event T d
  | 0, _, e => e
  | _+1, .inl i, e => Sum.inl (if e then T.closing i else T.opening i)
  | d+1, .inr (p,i), e => Sum.inr (p, endpoint T d i e)

def port (T : Template) (d : ℕ) (e : T.Event) (last : Bool) : Event T (d+1) :=
  match e with
  | .inl v => Sum.inl v
  | .inr p => Sum.inr (p, terminal T d last)

def arc (T : Template) : (d : ℕ) → Event T d → Event T d → Prop
  | 0, a, b => a = false ∧ b = true
  | d+1, a, b =>
    (∃ u v, T.arc u v ∧ a = port T d u true ∧ b = port T d v false) ∨
    ∃ p x y, arc T d x y ∧ a = Sum.inr (p,x) ∧ b = Sum.inr (p,y)

end Lax833301.Expansion
end

-- Lax833301.Realization
section
namespace Lax833301.Realization.edge
end Lax833301.Realization.edge

namespace Lax833301.Realization

open Schedules Expansion

abbrev Node (T : Template) (d : ℕ) := Event T d ⊕ Interval T d

def nodeArc {T : Template} {d : ℕ} : Node T d → Node T d → Prop
  | .inl u, .inl v => arc T d u v
  | .inl u, .inr i => u = endpoint T d i true
  | _, _ => False

end Lax833301.Realization
end
