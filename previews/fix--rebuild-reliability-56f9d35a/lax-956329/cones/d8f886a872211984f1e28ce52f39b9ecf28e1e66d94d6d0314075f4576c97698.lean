-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic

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

abbrev Owner (m : ℕ) := Fin m × Fin m

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.OneRound
section
namespace Lax956329.OneRound
end Lax956329.OneRound
end

-- Lax956329.OccurrenceLayout
section
namespace Lax956329.OccurrenceLayout

open Hierarchy OneRound

/-- A low coordinate gives the occurrence type, and the high coordinate gives its owner. -/
def number (s m : ℕ) : Owner s × Owner m ≃ Owner (s*m) :=
  let c : Fin m × Fin s ≃ Fin (s*m) := finProdFinEquiv.trans (finCongr (Nat.mul_comm m s))
  { toFun := fun (a,u) => (c (u.1,a.1),c (u.2,a.2))
    invFun := fun z => (((c.symm z.1).2,(c.symm z.2).2),((c.symm z.1).1,(c.symm z.2).1))
    left_inv := by rintro ⟨⟨a,b⟩,⟨u,v⟩⟩; simp
    right_inv := by rintro ⟨u,v⟩; simp }

end Lax956329.OccurrenceLayout
end
