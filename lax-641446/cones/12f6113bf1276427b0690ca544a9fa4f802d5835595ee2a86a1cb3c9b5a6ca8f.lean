-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.VecNotation
import Mathlib.Data.Finset.Max
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.List.OfFn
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

end Lax641446.GapReduction
end

-- Lax641446.ClauseGates
section
namespace Lax641446.ClauseGates

open Lax641446.GapReduction

open scoped Classical

noncomputable section

def literals (c : Clause) : Fin 3 → Literal := ![c.first,c.second,c.third]

def positions {A : Type} (address : ℕ → A) (c : Clause) : Fin 3 → A := fun i => address ((literals c i).index)

def pattern (c : Clause) : Fin 3 → Bool := fun i => !(literals c i).positive

def publicValue {K A : Type} [Field K] (F : Formula) (address : ℕ → A) (s : Fin 3 → A) (a : Fin 3 → Bool) : K :=
  if ∃ c∈F, positions address c=s ∧ pattern c=a then 1 else 0

def value {K : Type} [Field K] (bit : Bool) : K := if bit then 1 else 0

def matchValue {K : Type} [Field K] (z : K) (wanted : Bool) : K := if wanted then z else 1-z

def Identities {K A : Type} [Field K] (F : Formula) (address : ℕ → A) (X : A → K)
    (Y Z : (Fin 3 → A) → (Fin 3 → Bool) → K) : Prop :=
  (∀ p, X p ^ 2 - X p = 0) ∧ ∀ s a,
    Y s a = publicValue F address s a * matchValue (X (s 0)) (a 0) ∧
    Z s a = matchValue (X (s 1)) (a 1) * matchValue (X (s 2)) (a 2) ∧
    Y s a * Z s a = 0

axiom complete {K A : Type} [Field K] (F : Formula) (address : ℕ → A) (assignment : A → Bool)
    (sat : ∀ c∈F, c.eval (fun n => assignment (address n))=true) :
    ∃ (Y Z : (Fin 3 → A) → (Fin 3 → Bool) → K),
      Identities F address (fun x => value (assignment x)) Y Z

end

end Lax641446.ClauseGates
end
