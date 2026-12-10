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

end Lax833301.Expansion
end

-- Lax833301.SerialOrder
section
namespace Lax833301.SerialOrder.total
end Lax833301.SerialOrder.total

namespace Lax833301.SerialOrder

open Schedules Expansion

def radix (T : Template) (time : T.Event → ℕ) := 2 + ∑ e, time e

def length (T : Template) (time : T.Event → ℕ) (d : ℕ) := (radix T time)^(d+1)

def run (T : Template) (time : T.Event → ℕ) : (d : ℕ) → ℕ → Clock T d
  | 0, a => fun (e : Bool) => if e then a+1 else a
  | d+1, a => Sum.elim (fun v => a + time (.inl v) * length T time d)
      (fun (p,v) => run T time d (a + time (.inr p) * length T time d) v)

end Lax833301.SerialOrder
end
