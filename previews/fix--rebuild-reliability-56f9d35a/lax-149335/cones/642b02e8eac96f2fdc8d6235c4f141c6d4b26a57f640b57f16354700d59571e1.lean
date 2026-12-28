-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Nat.Notation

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

-- Lax149335.SimpleRationalTerms
section
namespace Lax149335.SimpleRationalTerms
end Lax149335.SimpleRationalTerms

namespace Lax149335.SimpleRationalTerms.SimpleTerm
end Lax149335.SimpleRationalTerms.SimpleTerm
end

-- Lax149335.SynchronisedLengths
section
namespace Lax149335.SynchronisedLengths

open Lax149335.Types Lax149335.SimpleRationalTerms

namespace SimpleTerm

variable {Bs : Type}

/-- The type `A₁* × (A₂* × ⋯ × (Aₙ* × 1))`. -/
def prodListTy : List Ty → Ty
  | [] => Ty.unit
  | A :: As => Ty.prod A⋆ (prodListTy As)

end SimpleTerm

open SimpleTerm

end Lax149335.SynchronisedLengths
end
