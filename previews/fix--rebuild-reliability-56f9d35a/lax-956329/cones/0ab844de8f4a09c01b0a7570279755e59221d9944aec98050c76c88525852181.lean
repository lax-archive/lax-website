-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy

open Instances Lax434930.PolynomialTime

abbrev Label := Fin 8

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.QueryCircuit
section
namespace Lax956329.QueryCircuit

open Hierarchy

abbrev Pos := Fin 22

abbrev Vector := Pos → Bool

def readBit (v : Label) := decide (v.val%2 = 1)

def flag (v : Label) := decide (v.val/2%2 = 1)

def chain (verdict : Vector → Bool) (m : Vector) (j : Pos) (u v : Label) : Bool :=
  let next := flag u || decide (readBit u ≠ m j)
  decide ((j.val=0 → flag u=false) ∧
    (j.val+1<22 → flag v=next) ∧ (j.val+1=22 → verdict m=true ∨ next=true))

end Lax956329.QueryCircuit
end
