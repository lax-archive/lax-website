-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

-- Lax641446.RowElimination
section
namespace Lax641446.RowElimination

abbrev Row (F : Type) (m : ℕ) := Fin m → F

variable {F : Type} [Field F] {m n : ℕ}

def tabulate (x : Row F m) : Row F m :=
  let v := List.ofFn x
  fun i => v.get (i.cast List.length_ofFn.symm)

variable [DecidableEq F]

end Lax641446.RowElimination
end
