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

-- Lax833301.Expansion
section
namespace Lax833301.Expansion.arc
end Lax833301.Expansion.arc

namespace Lax833301.Expansion.endpoint
end Lax833301.Expansion.endpoint

namespace Lax833301.Expansion.uses
end Lax833301.Expansion.uses

namespace Lax833301.Expansion

open Schedules

def Event (T : Template) : ℕ → Type
  | 0 => Bool
  | d+1 => T.Fixed ⊕ (T.Probe × Event T d)

def Coord : ℕ → Type
  | 0 => Unit
  | d+1 => Kind × Coord d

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

noncomputable def load (T : Template) : (d : ℕ) → Clock T d → ℕ → Coord d → ℕ
  | 0, f, z, _ => if f false ≤ z ∧ z < f true then 1 else 0
  | d+1, f, z, (r,q) =>
    T.count (fun v => f (Sum.inl v)) z (fun i => T.color i = r) +
    ∑ p : T.Probe, if T.test p = r then load T d (child f p) z q else 0

end Lax833301.Expansion
end

-- Lax833301.SerialOrder
section
namespace Lax833301.SerialOrder

open Schedules Expansion

def radix (T : Template) (time : T.Event → ℕ) := 2 + ∑ e, time e

def length (T : Template) (time : T.Event → ℕ) (d : ℕ) := (radix T time)^(d+1)

def run (T : Template) (time : T.Event → ℕ) : (d : ℕ) → ℕ → Clock T d
  | 0, a => fun (e : Bool) => if e then a+1 else a
  | d+1, a => Sum.elim (fun v => a + time (.inl v) * length T time d)
      (fun (p,v) => run T time d (a + time (.inr p) * length T time d) v)

noncomputable def total (T : Template) : (d : ℕ) → Clock T d → ℕ → ℕ
  | 0, f, z => if f false ≤ z ∧ z < f true then 1 else 0
  | d+1, f, z => T.count (fun v => f (.inl v)) z (fun _ => True) +
      ∑ p : T.Probe, total T d (child f p) z

axiom bounds (T : Template) (B : ℕ) (time : T.Event → ℕ) (good : T.Good B time)
    (d : ℕ) : Legal T d (run T time d 0) ∧
      (∀ z q, load T d (run T time d 0) z q ≤ 11) ∧
      ∀ z, total T d (run T time d 0) z ≤ 11*d+1

end Lax833301.SerialOrder
end
