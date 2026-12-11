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

end Lax833301.Schedules
end

-- Lax833301.Expansion
section
namespace Lax833301.Expansion
end Lax833301.Expansion
end

-- Lax833301.SerialOrder
section
namespace Lax833301.SerialOrder

open Schedules Expansion

def radix (T : Template) (time : T.Event → ℕ) := 2 + ∑ e, time e

def length (T : Template) (time : T.Event → ℕ) (d : ℕ) := (radix T time)^(d+1)

end Lax833301.SerialOrder
end
