-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

abbrev Block (V : Type) := List (List (V × Bool))

def Valid (B : Block U) := ∀ c ∈ B, 0 < c.length ∧ c.length ≤ 3

def Holds (B : Block U) (x : U → Bool) :=
  ∀ c ∈ B, ∃ l ∈ c, x l.1 = l.2

def Certified (M : ℕ) (P : (U → Bool) → Prop) :=
  ∃ (A : Type) (_ : Fintype A) (B : Block (U ⊕ A)),
    Fintype.card A ≤ M ∧ B.length ≤ M ∧ Valid B ∧
      ∀ x, P x ↔ ∃ y, Holds B (Sum.elim x y)

end Lax633021.BooleanBlocks
end

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

abbrev Literal (n : ℕ) := Fin n × Bool

abbrev Clause (n : ℕ) := List (Literal n)

structure Formula where
  numVars : ℕ
  clauses : List (Clause numVars)

def Satisfiable (F : Formula) : Prop :=
  ∃ assignment : Fin F.numVars → Bool,
    ∀ clause ∈ F.clauses, ∃ literal ∈ clause, assignment literal.1 = literal.2

def WidthAtMost (k : ℕ) (F : Formula) : Prop :=
  ∀ clause ∈ F.clauses, clause.length ≤ k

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

noncomputable def occurrences (P : Formula) (x : Fin P.numVars) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, l.1 = x

noncomputable def satisfied (P : Formula) (a : Fin P.numVars → Bool) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, a l.1 = l.2

end Lax633021.ClauseTriangles
end

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest
end Lax633021.TensorTest
end

-- Lax633021.GridGap
section
namespace Lax633021.GridGap
end Lax633021.GridGap
end

-- Lax633021.LineChecks
section
namespace Lax633021.LineChecks

open TensorTest GridGap

open scoped Classical

variable {X K : Type} [Field K] {d : ℕ}

noncomputable def mistakes {Y : Type} [Fintype Y] (P : Y → Prop) :=
  ∑ z, if P z then (0 : ℕ) else 1

end Lax633021.LineChecks
end

-- Lax633021.PackBlocks
section
namespace Lax633021.PackBlocks

open BooleanBlocks ClauseTriangles LineChecks Lax489179.Satisfiability

axiom pack {I V : Type} [Fintype I] [Fintype V] (U : I → Type)
    (u : ∀ i, U i) (e : ∀ i, U i → V) (P : ∀ i, (U i → Bool) → Prop)
    (M D : ℕ) (hd : 0 < D) (tests : ∀ i, Certified M (P i))
    (reads : ∀ v, ∃ s : Finset I, s.card ≤ D ∧ ∀ i a, e i a = v → i ∈ s) :
    ∃ Q : Formula, WidthAtMost 3 Q ∧ NonemptyRows Q ∧
      Q.numVars ≤ Fintype.card V + Fintype.card I*M ∧
      Fintype.card I ≤ Q.clauses.length ∧ Q.clauses.length ≤ Fintype.card I*(M+1) ∧
      (∀ v, (occurrences Q v).card ≤ D*(M+1)) ∧
      ((∃ x, ∀ i, P i (x ∘ e i)) → Satisfiable Q) ∧
      ∀ a, ∃ x, mistakes (fun i => P i (x ∘ e i)) ≤
        Q.clauses.length - (satisfied Q a).card

end Lax633021.PackBlocks
end
