-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

-- Lax641446.RowElimination
section
namespace Lax641446.RowElimination

abbrev Row (F : Type) (m : ℕ) := Fin m → F

variable {F : Type} [Field F] {m n : ℕ}

def units (F : Type) [Field F] (m : ℕ) : List (Row F m) :=
  List.ofFn fun i => Pi.single i 1

variable [DecidableEq F]

end Lax641446.RowElimination
end
