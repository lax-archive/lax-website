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

-- Lax833301.Expansion
section
namespace Lax833301.Expansion.Legal
end Lax833301.Expansion.Legal

namespace Lax833301.Expansion.arc
end Lax833301.Expansion.arc

namespace Lax833301.Expansion.endpoint
end Lax833301.Expansion.endpoint

namespace Lax833301.Expansion.load
end Lax833301.Expansion.load

namespace Lax833301.Expansion.port
end Lax833301.Expansion.port

namespace Lax833301.Expansion.terminal
end Lax833301.Expansion.terminal

namespace Lax833301.Expansion.uses
end Lax833301.Expansion.uses

namespace Lax833301.Expansion

open Schedules

def Event (T : Template) : ℕ → Type
  | 0 => Bool
  | d+1 => T.Fixed ⊕ (T.Probe × Event T d)

abbrev Clock (T : Template) (d : ℕ) := Event T d → ℕ

def child {T : Template} {d : ℕ} (f : Clock T (d+1)) (p : T.Probe) : Clock T d :=
  fun x => f (Sum.inr (p,x))

end Lax833301.Expansion
end

-- Lax833301.SerialOrder
section
namespace Lax833301.SerialOrder.run
end Lax833301.SerialOrder.run

namespace Lax833301.SerialOrder

open Schedules Expansion

noncomputable def total (T : Template) : (d : ℕ) → Clock T d → ℕ → ℕ
  | 0, f, z => if f false ≤ z ∧ z < f true then 1 else 0
  | d+1, f, z => T.count (fun v => f (.inl v)) z (fun _ => True) +
      ∑ p : T.Probe, total T d (child f p) z

end Lax833301.SerialOrder
end
