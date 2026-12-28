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

/-- A coded presentation is the pair of its two components. -/
def presentationCodeEquiv : PresentationCode ≃ ℕ × List (List (ℕ × Bool)) where
  toFun c := (c.gens, c.relators)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

end Lax696206.ManyOneEquivalence
end
