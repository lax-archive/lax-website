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

/-- A tuple of arity `n` over `T`. -/
def Tuple (T : Type) (n: ℕ) := Fin n → T

/-- A relation of arity `arity` over `T`: a finite multiset of tuples. -/
def Relation (T) (arity: ℕ) := Multiset (Tuple T arity)

/-- A database: a list of named relations, each with its arity. -/
def Database (T) := List (String × Σ n, Relation T n)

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

/-- The relation `Personnel` of the paper's Table 1: id, name, position, city. -/
def personnel : Relation String 4 := Multiset.ofList [
  !["1", "Juma", "Director", "Nairobi"],
  !["2", "Paul", "Janitor", "Nairobi"],
  !["3", "David", "Analyst", "Paris"],
  !["4", "Ellen", "Field agent", "Beijing"],
  !["5", "Aaheli", "Double agent", "Paris"],
  !["6", "Nancy", "HR", "Paris"],
  !["7", "Jing", "Analyst", "Beijing"]]

/-- The database `I`, with its one relation. -/
def instanceI : Database String := [("Personnel", ⟨4, personnel⟩)]

end Lax392996.PersonnelExample
end
