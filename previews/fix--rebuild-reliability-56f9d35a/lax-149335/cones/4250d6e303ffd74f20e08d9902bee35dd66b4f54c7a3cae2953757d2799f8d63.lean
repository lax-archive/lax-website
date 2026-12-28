-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Nat.Notation
import Mathlib.Data.Set.Defs

-- Lax149335.Types
section
namespace Lax149335.Types

/-- Types: the unit type `1`, products `A × B`, co-products `A + B` and lists `A*`. -/
inductive Ty : Type
  | unit : Ty
  | prod : Ty → Ty → Ty
  | sum : Ty → Ty → Ty
  | list : Ty → Ty
  deriving DecidableEq, Repr

namespace Ty

/-- Notation `A ⊗ B` for the product type. -/
infixl:70 " ⊗ " => Ty.prod

/-- Notation `A ⊕' B` for the co-product type. -/
infixl:65 " ⊕' " => Ty.sum

/-- Notation `A⋆` for the list type. -/
postfix:max "⋆" => Ty.list

/-- The set denoted by a type. -/
def den : Ty → Type
  | .unit => Unit
  | .prod A B => den A × den B
  | .sum A B => den A ⊕ den B
  | .list A => List (den A)

/-- Notation `⟦A⟧` for the set denoted by a type. -/
notation "⟦" A "⟧" => Ty.den A

end Ty

end Lax149335.Types
end

-- Lax149335.RationalFunctions
section
namespace Lax149335.RationalFunctions

open Lax149335.Types

variable {α β : Type}

/-- Regular expressions over the product monoid `α* × β*`. -/
inductive RatExp (α β : Type) : Type
  | zero : RatExp α β
  | atom : List α → List β → RatExp α β
  | plus : RatExp α β → RatExp α β → RatExp α β
  | cat : RatExp α β → RatExp α β → RatExp α β
  | star : RatExp α β → RatExp α β

end Lax149335.RationalFunctions
end
