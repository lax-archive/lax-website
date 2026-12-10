-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Pi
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

end Lax833301.Schedules
end

-- Lax833301.Expansion
section
namespace Lax833301.Expansion
end Lax833301.Expansion

namespace Lax833301.Expansion.Event
end Lax833301.Expansion.Event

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
end

-- Lax833301.Realization
section
namespace Lax833301.Realization.edge
end Lax833301.Realization.edge

namespace Lax833301.Realization.nodeArc
end Lax833301.Realization.nodeArc

namespace Lax833301.Realization

open Schedules Expansion

abbrev Bits (t : ℕ) := Fin t → Bool

end Lax833301.Realization
end

-- Lax833301.RedCounting
section
namespace Lax833301.RedCounting

open Realization

noncomputable def classes {t : ℕ} {P : Type} (part : Bits t → P) : Finset P := by
  classical exact Finset.univ.image part

def Mixed {t : ℕ} {P : Type} (part : Bits t → P) (j : Fin t) : Prop :=
  ∃ x y, part x = part y ∧ x j ≠ y j

abbrev Marker (b t : ℕ) := Fin b × Fin t × Fin t

structure Observation (b t w : ℕ) where
  Part : Type
  opening : Fin b → Bits t → Part
  marker : Marker b t → Bits t → Part
  red : Fin t → Finset Part
  openingSmall : ∀ a, (classes (opening a)).card ≤ w+2
  groupSmall : ∀ a i k, Mixed (opening a) i → (classes (marker (a,i,k))).card ≤ w+2
  apart : ∀ a b x y, marker a x = marker b y → a = b
  witnesses : ∀ a j x y, marker a x = marker a y → x j ≠ y j → marker a x ∈ red j
  degree : ∀ j, (red j).card ≤ w

axiom bound {b t w l : ℕ} (O : Observation b t w) (ht : 0 < t) (hl : w+2 < 2^(l+1)) :
  b * (t-l)^2 ≤ w

end Lax833301.RedCounting
end
