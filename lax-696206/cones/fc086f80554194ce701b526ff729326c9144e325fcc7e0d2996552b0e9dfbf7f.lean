-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Function

-- Lax696206.Systems
section
namespace Lax696206.Systems

/-- A system of equations over the variables `Y`. -/
structure System (Y : Type) where
  /-- The unit variable `e`. -/
  unit : Y
  /-- The equations: the triple `(a, b, c)` is the equation `ab = c`. -/
  eqs : Set (Y × Y × Y)
  /-- The marked variable `t`. -/
  marked : Y

end Lax696206.Systems
end

-- Lax696206.WiringEquations
section
namespace Lax696206.WiringEquations

open Lax696206.Systems

variable {Y : Type}

/-- The set `𝓡†`: the equations of the system and the wiring equations `ye = y` and `ey = y` of
every variable `y`. -/
def eqsPlus (I : System Y) : Set (Y × Y × Y) :=
  I.eqs ∪ {q | ∃ y, q = (y, I.unit, y) ∨ q = (I.unit, y, y)}

end Lax696206.WiringEquations
end

-- Lax696206.Gadgets
section
namespace Lax696206.Gadgets

open Lax696206.Systems Lax696206.WiringEquations

variable {Y : Type}

/-- The gadgets of the system `I`. -/
inductive Gadget (I : System Y) : Type where
  /-- The equation gadget of an equation `ab = c` of `𝓡†`. -/
  | eqn (a b c : Y) (h : (a, b, c) ∈ eqsPlus I) : Gadget I
  /-- The calibration gadget `d₀`. -/
  | cal : Gadget I

end Lax696206.Gadgets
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

-- Lax696206.SixLists
section
namespace Lax696206.SixLists
end Lax696206.SixLists
end

-- Lax696206.FirstLast
section
namespace Lax696206.FirstLast
end Lax696206.FirstLast
end

-- Lax696206.SiblingGraph
section
namespace Lax696206.SiblingGraph
end Lax696206.SiblingGraph
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks

open Lax696206.Systems Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SiblingGraph
  Lax696206.FirstLast

variable {Y : Type}

/-- An entry, a sibling, or an exit, for a gadget and slot labels of the system `I`. -/
inductive Block (I : System Y) : Type where
  /-- The entry `[d v]`. -/
  | entry (d : Gadget I) (v : Slot Y) : Block I
  /-- The sibling `[v̄ v']`. -/
  | sibling (v v' : Slot Y) : Block I
  /-- The exit `[v̄ d̄]`. -/
  | exit (v : Slot Y) (d : Gadget I) : Block I

end Lax696206.Blocks
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.RootLists
section
namespace Lax696206.RootLists
end Lax696206.RootLists
end

-- Lax696206.SystemDTD
section
namespace Lax696206.SystemDTD

open Lax696206.Systems Lax696206.DTDs Lax696206.SlotLabels Lax696206.Gadgets Lax696206.SixLists
  Lax696206.RootLists

variable {Y : Type}

/-- The alphabet `Σ = V ∪ D ∪ {r}` of the DTD of the system `I`. -/
inductive Label (I : System Y) : Type where
  /-- The root label `r`. -/
  | root : Label I
  /-- A slot label. -/
  | slot (v : Slot Y) : Label I
  /-- A gadget. -/
  | gadget (d : Gadget I) : Label I

end Lax696206.SystemDTD
end

-- Lax696206.Tags
section
namespace Lax696206.Tags

/-- A tag over the alphabet `α`: an opening tag `a` or a closing tag `ā`. -/
inductive Tag (α : Type) : Type where
  /-- The opening tag `a`. -/
  | opening (a : α) : Tag α
  /-- The closing tag `ā`. -/
  | closing (a : α) : Tag α

end Lax696206.Tags
end

-- Lax696206.Spelling
section
namespace Lax696206.Spelling

open Lax696206.Systems Lax696206.Tags Lax696206.SystemDTD Lax696206.Blocks

variable {Y : Type} {I : System Y}

/-- The spelling of a block: its two tags. -/
def spelling : Block I → List (Tag (Label I))
  | Block.entry d v => [Tag.opening (Label.gadget d), Tag.opening (Label.slot v)]
  | Block.sibling v v' => [Tag.closing (Label.slot v), Tag.opening (Label.slot v')]
  | Block.exit v d => [Tag.closing (Label.slot v), Tag.closing (Label.gadget d)]

/-- The homomorphism `σ`: it replaces every block of a word by its spelling. -/
def σ (u : List (Block I)) : List (Tag (Label I)) :=
  u.flatMap spelling

end Lax696206.Spelling
end

-- Lax696206.Wrap
section
namespace Lax696206.Wrap

open Lax696206.Systems Lax696206.Tags Lax696206.SlotLabels Lax696206.SystemDTD
  Lax696206.Blocks Lax696206.Spelling

variable {Y : Type}

/-- The word `wrap(u) = r S σ(u) L̄_t r̄`. -/
def wrap (I : System Y) (u : List (Block I)) : List (Tag (Label I)) :=
  [Tag.opening Label.root, Tag.opening (Label.slot Slot.S)] ++ σ u ++
    [Tag.closing (Label.slot (Slot.L I.marked)), Tag.closing Label.root]

end Lax696206.Wrap
end
