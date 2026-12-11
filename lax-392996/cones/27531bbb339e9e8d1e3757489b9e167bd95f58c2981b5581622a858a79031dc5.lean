-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Monoid.Canonical.Defs
import Mathlib.Algebra.Order.Ring.Defs
import Mathlib.Algebra.Ring.Defs
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Multiset.AddSub
import Mathlib.Data.Multiset.Basic
import Mathlib.Data.Multiset.Bind
import Mathlib.Data.Multiset.Count
import Mathlib.Data.Multiset.Dedup
import Mathlib.Data.Multiset.Filter
import Mathlib.Data.Multiset.MapFold
import Mathlib.Data.Multiset.Sort
import Mathlib.Data.Nat.Init
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Data.String.Basic
import Mathlib.Logic.Basic
import Mathlib.Order.Basic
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

end Lax392996.Databases
end

-- Lax392996.SemiringsWithMonus
section
namespace Lax392996.SemiringsWithMonus
end Lax392996.SemiringsWithMonus
end

-- Lax392996.AnnotatedDatabases
section
namespace Lax392996.AnnotatedDatabases

open Lax392996.Databases Lax392996.SemiringsWithMonus

universe u

variable {T : Type} [ValueType T] {K : Type} [Zero K] {n : ℕ}

/-- An annotated tuple: a tuple paired with an annotation, ordered
lexicographically. -/
abbrev AnnotatedTuple (T : Type) (K : Type u) (n: ℕ) := Tuple T n ×ₗ K

/-- A `K`-relation of arity `arity`: a finite multiset of annotated tuples. -/
def AnnotatedRelation (T : Type) (K : Type u) (arity: ℕ) := Multiset (AnnotatedTuple T K arity)

/-- A `K`-instance: a list of named annotated relations, each with its arity. -/
def AnnotatedDatabase (T : Type) (K : Type u) := List (String × Σ n, AnnotatedRelation T K n)

end Lax392996.AnnotatedDatabases
end

-- Lax392996.RelationalAlgebra
section
namespace Lax392996.RelationalAlgebra
end Lax392996.RelationalAlgebra
end

-- Lax392996.AnnotatedSemantics
section
namespace Lax392996.AnnotatedSemantics
end Lax392996.AnnotatedSemantics
end

-- Lax392996.BooleanFunctions
section
namespace Lax392996.BooleanFunctions

open Lax392996.SemiringsWithMonus

variable {X : Type}

/-- The type of Boolean functions over Boolean assignments to `X`:
`(X → Bool) → Bool` with pointwise operations. -/
def BoolFunc (X : Type) := (X → Bool) → Bool

end Lax392996.BooleanFunctions
end

-- Lax392996.PersonnelExample
section
namespace Lax392996.PersonnelExample
end Lax392996.PersonnelExample
end

-- Lax392996.ProbabilisticDatabases
section
namespace Lax392996.ProbabilisticDatabases
end Lax392996.ProbabilisticDatabases
end

-- Lax392996.ProvenanceExample
section
namespace Lax392996.ProvenanceExample

open Lax392996.SemiringsWithMonus Lax392996.BooleanFunctions Lax392996.Databases

open Lax392996.AnnotatedDatabases Lax392996.RelationalAlgebra Lax392996.AnnotatedSemantics

open Lax392996.ProbabilisticDatabases Lax392996.PersonnelExample

/-- The variable `t_i`, as the Boolean function reading it off a valuation. -/
def t (i : Fin 7) : BoolFunc (Fin 7) := fun ν => ν i

/-- `Personnel` annotated: the tuple with id `i` carries `t_i`. -/
def personnelB : AnnotatedRelation String (BoolFunc (Fin 7)) 4 := Multiset.ofList [
  toLex (!["1", "Juma", "Director", "Nairobi"], t 0),
  toLex (!["2", "Paul", "Janitor", "Nairobi"], t 1),
  toLex (!["3", "David", "Analyst", "Paris"], t 2),
  toLex (!["4", "Ellen", "Field agent", "Beijing"], t 3),
  toLex (!["5", "Aaheli", "Double agent", "Paris"], t 4),
  toLex (!["6", "Nancy", "HR", "Paris"], t 5),
  toLex (!["7", "Jing", "Analyst", "Beijing"], t 6)]

/-- The `B[X]`-instance `Î`. -/
def instanceB : AnnotatedDatabase String (BoolFunc (Fin 7)) := [("Personnel", ⟨4, personnelB⟩)]

end Lax392996.ProvenanceExample
end
