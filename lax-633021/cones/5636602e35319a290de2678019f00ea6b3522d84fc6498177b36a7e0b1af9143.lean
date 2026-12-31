-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Maps
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Int.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.NNReal.Basic
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Nat.Pairing
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Archimedean
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.DeriveFintype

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

end Lax489179.Satisfiability
end

-- Lax633021.GraphClasses
section
namespace Lax633021
end Lax633021
end

-- Lax956329.Instances
section
namespace Lax956329
end Lax956329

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

noncomputable def satisfied (P : Formula) (a : Fin P.numVars → Bool) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, a l.1 = l.2

end Lax633021.ClauseTriangles
end

-- Lax633021.WeightedIndependentSet
section
namespace Lax633021
end Lax633021

namespace Lax633021.WeightedIndependentSet
end Lax633021.WeightedIndependentSet
end

-- Lax633021.WeakETH
section
namespace Lax633021
end Lax633021
end

-- Lax633021.MISReduction
section
namespace Lax633021.MISReduction
end Lax633021.MISReduction
end

-- Lax633021.GapTest
section
namespace Lax633021.GapTest

open Lax489179.Satisfiability Lax956329 Lax633021 WeightedIndependentSet

open ClauseTriangles PowerClasses MISReduction

def Gap (P : Formula) (γ : ℝ) (yes : Prop) : Prop :=
  (yes → Satisfiable P) ∧
  (¬ yes → ∀ a, ((satisfied P a).card : ℝ) ≤ (1 - γ) * P.clauses.length)

end Lax633021.GapTest
end
