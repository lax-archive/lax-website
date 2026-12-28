-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Language
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs

-- Lax696206.Systems
section
namespace Lax696206.Systems
end Lax696206.Systems
end

-- Lax696206.SlotLabels
section
namespace Lax696206.SlotLabels

/-- The three ports. -/
inductive Port : Type where
  /-- The port `A`. -/
  | A : Port
  /-- The port `B`. -/
  | B : Port
  /-- The port `C`. -/
  | C : Port

/-- The slot labels over the variables `Y`. -/
inductive Slot (Y : Type) : Type where
  /-- The start label `S`. -/
  | S : Slot Y
  /-- A port, as a slot label. -/
  | port (p : Port) : Slot Y
  /-- The role copy `L_y` of the variable `y` as a left factor. -/
  | L (y : Y) : Slot Y
  /-- The role copy `R_y` of the variable `y` as a right factor. -/
  | R (y : Y) : Slot Y
  /-- The role copy `O_y` of the variable `y` as an output. -/
  | O (y : Y) : Slot Y

end Lax696206.SlotLabels
end

-- Lax696206.SiblingGraph
section
namespace Lax696206.SiblingGraph
end Lax696206.SiblingGraph
end

-- Lax696206.SiblingPaths
section
namespace Lax696206.SiblingPaths

open Lax696206.Systems Lax696206.SlotLabels Lax696206.SiblingGraph

variable {Y : Type}

/-- The word `Z` leads from `v` to `v'`: its first letter is `v` and its last letter is `v'`. -/
def LeadsFromTo (Z : List (Slot Y)) (v v' : Slot Y) : Prop :=
  Z.head? = some v ∧ Z.getLast? = some v'

end Lax696206.SiblingPaths
end
