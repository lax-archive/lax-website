-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy
end Lax956329.Hierarchy
end

-- Lax956329.QueryCircuit
section
namespace Lax956329.QueryCircuit

open Hierarchy

abbrev Pos := Fin 22

def nextPos (j : Pos) : Pos := ⟨(j.val+1)%22,Nat.mod_lt _ (by decide)⟩

end Lax956329.QueryCircuit
end
