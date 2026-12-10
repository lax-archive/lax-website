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

def Template.Active (T : Template) (f : T.Fixed → ℕ) (i : T.Blocker) (z : ℕ) : Prop :=
  f (T.opening i) ≤ z ∧ z < f (T.closing i)

noncomputable def Template.count (T : Template) (f : T.Fixed → ℕ) (z : ℕ)
    (keep : T.Blocker → Prop) : ℕ := by
  classical
  exact (Finset.univ.filter (fun i => T.Active f i z ∧ keep i)).card

end Lax833301.Schedules
end
