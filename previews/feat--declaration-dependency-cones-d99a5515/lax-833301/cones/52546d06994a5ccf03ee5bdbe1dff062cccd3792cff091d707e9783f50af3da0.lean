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

def Interval (T : Template) : ℕ → Type
  | 0 => Unit
  | d+1 => T.Blocker ⊕ (T.Probe × Interval T d)

def Coord : ℕ → Type
  | 0 => Unit
  | d+1 => Kind × Coord d

end Lax833301.Expansion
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

abbrev Group (t : ℕ) := Fin t × Fin t

abbrev Node (T : Template) (d : ℕ) := Event T d ⊕ Interval T d

abbrev Vertex (T : Template) (d t : ℕ) :=
  (Node T d × Fin t × Bits t) ⊕ (Coord d × Fin t) ⊕ (Interval T d × Group t × Bits t)

end Lax833301.Realization
end
