-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Defs
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

abbrev Literal (n : ℕ) := Fin n × Bool

abbrev Clause (n : ℕ) := List (Literal n)

structure Formula where
  numVars : ℕ
  clauses : List (Clause numVars)

end Lax489179.Satisfiability
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax633021.PowerClasses
section
namespace Lax633021.PowerClasses
end Lax633021.PowerClasses
end

-- Lax633021.ClauseTriangles
section
namespace Lax633021.ClauseTriangles

open Lax489179.Satisfiability Lax956329.Instances PowerClasses

open scoped Classical

abbrev Row (P : Formula) := Fin P.clauses.length

abbrev NonemptyRows (P : Formula) := ∀ i : Row P, P.clauses.get i ≠ []

def pad {n : ℕ} (c : Clause n) (h : c ≠ []) : Fin 3 → Literal n :=
  match c with
  | [] => False.elim (h rfl)
  | [x] => ![x,x,x]
  | [x,y] => ![x,y,y]
  | x :: y :: z :: _ => ![x,y,z]

end Lax633021.ClauseTriangles
end

-- Lax633021.ClauseLayout
section
namespace Lax633021.ClauseLayout

open Lax489179.Satisfiability ClauseTriangles

variable {A : Type} {P : Formula}

structure Layout (A : Type) where
  rotate : Equiv.Perm A
  link : Equiv.Perm A
  sign : A → Bool

abbrev Slots (P : Formula) := Row P × Fin 3

def lit (h : NonemptyRows P) (i : Slots P) :=
  pad (P.clauses.get i.1) (h i.1) i.2

def Represents (h : NonemptyRows P) (e : Slots P ↪ A) (L : Layout A) :=
  (∀ i, L.sign (e i) = (lit h i).2) ∧
  (∀ i, L.rotate (e i) = e (i.1,i.2+1)) ∧
  (∀ x, x ∉ Set.range e → L.sign x = false ∧ L.rotate x = x ∧ L.link x = x) ∧
  (∀ i, ∃ j, L.link (e i) = e j ∧ (lit h i).1 = (lit h j).1) ∧
  ∀ b : A → Bool, (∀ x, b (L.link x) = b x) →
    ∀ i j, (lit h i).1 = (lit h j).1 → b (e i) = b (e j)

end Lax633021.ClauseLayout
end
