-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic

-- Lax796640.Declarations
section
namespace Lax796640.Declarations

/-- Every requested identifier belongs to the supplied list. -/
def includes (available requested : List Nat) : Bool :=
  requested.all available.contains

/-- Set equality ignores order and repeated identifiers. -/
def sameMembers (left right : List Nat) : Bool :=
  includes left right && includes right left

end Lax796640.Declarations
end
