-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Multiset.AddSub
import Mathlib.Data.Multiset.Basic
import Mathlib.Data.Multiset.Bind
import Mathlib.Data.Multiset.Dedup
import Mathlib.Data.Multiset.Filter
import Mathlib.Data.Multiset.MapFold
import Mathlib.Data.Multiset.Sort
import Mathlib.Data.Nat.Init
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.String.Basic
import Mathlib.Logic.Basic
import Mathlib.Order.Defs.LinearOrder

-- Lax392996.Databases
section
namespace Lax392996.Databases

/-- The values of a database: a linearly ordered type with a zero, an
addition, a subtraction and a multiplication, the arithmetic of terms. -/
class ValueType (T : Type) extends Zero T, AddCommSemigroup T, Sub T, Mul T, LinearOrder T

variable {T : Type} [ValueType T] {n m : ℕ}

end Lax392996.Databases
end

-- Lax392996.RelationalAlgebra
section
namespace Lax392996.RelationalAlgebra
end Lax392996.RelationalAlgebra
end

-- Lax392996.MultisetSemantics
section
namespace Lax392996.MultisetSemantics
end Lax392996.MultisetSemantics
end

-- Lax392996.PersonnelExample
section
namespace Lax392996.PersonnelExample

open Lax392996.Databases Lax392996.RelationalAlgebra Lax392996.MultisetSemantics

/-- Strings as values, ordered as strings; the arithmetic of terms, which
the example does not use, is trivial on them. -/
instance instValueTypeString : ValueType String where
  zero := ""
  add _ _ := ""
  sub _ _ := ""
  mul _ _ := ""
  add_comm _ _ := rfl
  add_assoc _ _ _ := rfl

end Lax392996.PersonnelExample
end
