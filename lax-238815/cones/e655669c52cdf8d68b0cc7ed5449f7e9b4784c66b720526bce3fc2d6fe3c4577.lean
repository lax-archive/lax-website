-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax238815.Syntax
section
namespace Lax238815.Syntax
end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics
end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures
end Lax238815.OrderedStructures
end

-- Lax238815.FaithfulSteps
section
namespace Lax238815.FaithfulSteps

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- A step is faithful for domains with at least `n` elements: for every
finite `A` with at least `n` elements, the input has an ordered model with
domain `A` (`In A`) if and only if the output of some run `r` has one
(`Out r A`). -/
def FaithfulFrom (n : ℕ) {ι : Type} (In : Type → Prop) (Out : ι → Type → Prop) : Prop :=
  ∀ (A : Type) [Finite A], n ≤ Nat.card A → (In A ↔ ∃ r : ι, Out r A)

/-- A step is faithful: it is faithful for domains with at least two
elements. -/
def Faithful {ι : Type} (In : Type → Prop) (Out : ι → Type → Prop) : Prop :=
  FaithfulFrom 2 In Out

end Lax238815.FaithfulSteps
end
