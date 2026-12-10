-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sum

-- Lax183560.PathDecomposition
section
namespace Lax183560
end Lax183560

namespace Lax183560.PathDecomposition
end Lax183560.PathDecomposition

namespace Lax183560.PathDecomposition.PathDecomposition
end Lax183560.PathDecomposition.PathDecomposition
end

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

def endpoint (T : Template) : (d : ℕ) → Interval T d → Bool → Event T d
  | 0, _, e => e
  | _+1, .inl i, e => Sum.inl (if e then T.closing i else T.opening i)
  | d+1, .inr (p,i), e => Sum.inr (p, endpoint T d i e)

end Lax833301.Expansion
end

-- Lax833301.Realization
section
namespace Lax833301.Realization
end Lax833301.Realization

namespace Lax833301.Realization.edge
end Lax833301.Realization.edge

namespace Lax833301.Realization.nodeArc
end Lax833301.Realization.nodeArc
end

-- Lax833301.PathBags
section
namespace Lax833301.PathBags.occurs
end Lax833301.PathBags.occurs

namespace Lax833301.PathBags

open Schedules Expansion Realization Lax183560.PathDecomposition

def near {T : Template} {d : ℕ} (S : Finset (Event T d)) (i : Interval T d) : Prop :=
  endpoint T d i false ∈ S ∨ endpoint T d i true ∈ S

end Lax833301.PathBags
end
