-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Defs
import Mathlib.Algebra.Group.Defs
import Mathlib.Computability.Primrec.List
import Mathlib.Computability.Reduce
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Order.Fin.Basic

-- Lax696206.Solutions
section
namespace Lax696206.Solutions
end Lax696206.Solutions
end

-- Lax696206.SolvabilityProblem
section
namespace Lax696206.SolvabilityProblem
end Lax696206.SolvabilityProblem
end

-- Lax696206.Presentations
section
namespace Lax696206.Presentations

/-- A word over `X ∪ X⁻¹`. -/
abbrev Word (X : Type) : Type := List (X × Bool)

variable {X : Type}

/-- A finite presentation with generators `X`. -/
structure Presentation (X : Type) where
  /-- The relators. -/
  relators : Set (Word X)
  /-- There are finitely many relators. -/
  finite : relators.Finite

end Lax696206.Presentations
end

-- Lax696206.Survival
section
namespace Lax696206.Survival
end Lax696206.Survival
end

-- Lax696206.ManyOneEquivalence
section
namespace Lax696206.ManyOneEquivalence

open Lax696206.Presentations Lax696206.Solutions Lax696206.SolvabilityProblem Lax696206.Survival

/-- A coded presentation over the generators `0, …, n - 1`. -/
structure PresentationCode where
  /-- The number `n` of generators. -/
  gens : ℕ
  /-- The relators. -/
  relators : List (List (ℕ × Bool))

/-- The word over the generators `0, …, n - 1` described by a list of letters; letters whose
number is at least `n` are skipped. -/
def toWord (n : ℕ) (v : List (ℕ × Bool)) : Word (Fin n) :=
  v.filterMap fun y => if h : y.1 < n then some (⟨y.1, h⟩, y.2) else none

/-- The presentation described by a code. -/
def PresentationCode.toPresentation (c : PresentationCode) : Presentation (Fin c.gens) where
  relators := {r | r ∈ c.relators.map (toWord c.gens)}
  finite := List.finite_toSet _

end Lax696206.ManyOneEquivalence
end
