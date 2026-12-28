-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Sum

-- Lax833301.Schedules
section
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

def Template.Respects (T : Template) (time : T.Event → ℕ) : Prop :=
  ∀ u v, T.arc u v → time u < time v

def Template.Active (T : Template) (f : T.Fixed → ℕ) (i : T.Blocker) (z : ℕ) : Prop :=
  f (T.opening i) ≤ z ∧ z < f (T.closing i)

noncomputable def Template.count (T : Template) (f : T.Fixed → ℕ) (z : ℕ)
    (keep : T.Blocker → Prop) : ℕ := by
  classical
  exact (Finset.univ.filter (fun i => T.Active f i z ∧ keep i)).card

def Template.Succeeds (T : Template) (time : T.Event → ℕ) : Prop :=
  ∀ p i, T.color i = T.test p → ¬ T.Active (time ∘ Sum.inl) i (time (.inr p))

noncomputable def Template.frontier (T : Template) (time : T.Event → ℕ) (z : ℕ) : ℕ := by
  classical
  exact (Finset.univ.filter (fun u => time u ≤ z ∧
    ∃ v, z < time v ∧ v ≠ Sum.inl T.collector ∧ T.arc u v)).card

structure Template.Good (T : Template) (B : ℕ) (time : T.Event → ℕ) : Prop where
  respects : T.Respects time
  injective : Function.Injective time
  spanned : ∀ e, time (.inl T.entry) ≤ time e ∧ time e ≤ time (.inl T.exit)
  succeeds : T.Succeeds time
  load : ∀ z, T.count (time ∘ Sum.inl) z (fun _ => True) ≤ 11
  boundary : ∀ z, T.frontier time z ≤ B

end Lax833301.Schedules
end
