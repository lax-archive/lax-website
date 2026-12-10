-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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
namespace Lax833301.Expansion.arc
end Lax833301.Expansion.arc

namespace Lax833301.Expansion.endpoint
end Lax833301.Expansion.endpoint

namespace Lax833301.Expansion.load
end Lax833301.Expansion.load

namespace Lax833301.Expansion.uses
end Lax833301.Expansion.uses

namespace Lax833301.Expansion

open Schedules

def Event (T : Template) : ℕ → Type
  | 0 => Bool
  | d+1 => T.Fixed ⊕ (T.Probe × Event T d)

def terminal (T : Template) : (d : ℕ) → Bool → Event T d
  | 0, endPoint => endPoint
  | _+1, endPoint => Sum.inl (if endPoint then T.exit else T.entry)

def port (T : Template) (d : ℕ) (e : T.Event) (last : Bool) : Event T (d+1) :=
  match e with
  | .inl v => Sum.inl v
  | .inr p => Sum.inr (p, terminal T d last)

abbrev Clock (T : Template) (d : ℕ) := Event T d → ℕ

def child {T : Template} {d : ℕ} (f : Clock T (d+1)) (p : T.Probe) : Clock T d :=
  fun x => f (Sum.inr (p,x))

/-- Respect the local arcs and keep every copy between its entry and exit. -/
def Legal (T : Template) : (d : ℕ) → Clock T d → Prop
  | 0, f => f false < f true
  | d+1, f =>
    (∀ p, Legal T d (child f p)) ∧
    (∀ u v, T.arc u v → f (port T d u true) < f (port T d v false)) ∧
    ∀ x, f (terminal T (d+1) false) ≤ f x ∧ f x ≤ f (terminal T (d+1) true)

end Lax833301.Expansion
end
