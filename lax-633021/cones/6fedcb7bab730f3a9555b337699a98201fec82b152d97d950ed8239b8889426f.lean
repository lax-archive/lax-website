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
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax489179.Satisfiability
section
namespace Lax489179.Satisfiability

abbrev Literal (n : ℕ) := Fin n × Bool

abbrev Clause (n : ℕ) := List (Literal n)

structure Formula where
  numVars : ℕ
  clauses : List (Clause numVars)

def WidthAtMost (k : ℕ) (F : Formula) : Prop :=
  ∀ clause ∈ F.clauses, clause.length ≤ k

end Lax489179.Satisfiability
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

structure Graph where
  n : ℕ
  graph : SimpleGraph (Fin n)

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

abbrev Position (P : Formula) := Fin (P.clauses.length * 3)

abbrev NonemptyRows (P : Formula) := ∀ i : Row P, P.clauses.get i ≠ []

def pad {n : ℕ} (c : Clause n) (h : c ≠ []) : Fin 3 → Literal n :=
  match c with
  | [] => False.elim (h rfl)
  | [x] => ![x,x,x]
  | [x,y] => ![x,y,y]
  | x :: y :: z :: _ => ![x,y,z]

def row {P : Formula} (v : Position P) : Row P :=
  (finProdFinEquiv (m := P.clauses.length) (n := 3) |>.symm v).1

def label {P : Formula} (h : NonemptyRows P) (v : Position P) : Literal P.numVars :=
  pad (P.clauses.get (row v)) (h (row v)) (finProdFinEquiv.symm v).2

def graph (P : Formula) (h : NonemptyRows P) : Graph where
  n := P.clauses.length * 3
  graph :=
    { Adj := fun u v => u ≠ v ∧
        (row (P := P) u = row (P := P) v ∨
          ((label h u).1 = (label h v).1 ∧ (label h u).2 ≠ (label h v).2))
      symm := ⟨fun _ _ a => ⟨a.1.symm, a.2.imp Eq.symm (fun b => ⟨b.1.symm, b.2.symm⟩)⟩⟩
      loopless := ⟨fun _ a => a.1 rfl⟩ }

noncomputable def satisfied (P : Formula) (a : Fin P.numVars → Bool) : Finset (Row P) :=
  Finset.univ.filter fun i => ∃ l ∈ P.clauses.get i, a l.1 = l.2

axiom independence (P : Formula) (hw : WidthAtMost 3 P) (h : NonemptyRows P) :
    (∀ a, (satisfied P a).card ≤ (graph P h).graph.indepNum) ∧
    ∃ a, (graph P h).graph.indepNum ≤ (satisfied P a).card

end Lax633021.ClauseTriangles
end
