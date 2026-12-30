-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Positivity

-- Lax641446.FiniteCuts
section
namespace Lax641446.FiniteCuts
end Lax641446.FiniteCuts
end

-- Lax641446.GapReduction
section
namespace Lax641446.GapReduction

open Lax641446.FiniteCuts

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

structure Clause where
  first : Literal
  second : Literal
  third : Literal
  deriving DecidableEq

/-- Exactly three literals per clause; repetitions are permitted. -/
abbrev Formula := List Clause

def Literal.eval (v : ℕ → Bool) (l : Literal) : Bool :=
  if l.positive then v l.index else !(v l.index)

def Clause.eval (v : ℕ → Bool) (c : Clause) : Bool :=
  c.first.eval v || c.second.eval v || c.third.eval v

def Satisfiable (F : Formula) : Prop :=
  ∃ v : ℕ → Bool, ∀ c ∈ F, c.eval v = true

end Lax641446.GapReduction
end

-- Lax641446.FormulaAddresses
section
namespace Lax641446.FormulaAddresses

open Lax641446.GapReduction

def names (F : Formula) := F.flatMap (fun c => [c.first.index,c.second.index,c.third.index])

def width (F : Formula) := (3*F.length+1).log2+1

def address (F : Formula) (n : ℕ) : Finset (Fin (width F)) :=
  Finset.univ.filter (fun i => ((names F).idxOf n).testBit i.val)

axiom assignment (F : Formula) :
    Satisfiable F ↔ ∃ bits : Finset (Fin (width F)) → Bool, ∀ c∈F, c.eval (fun n => bits (address F n))=true

end Lax641446.FormulaAddresses
end
