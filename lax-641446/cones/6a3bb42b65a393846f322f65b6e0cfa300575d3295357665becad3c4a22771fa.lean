-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

-- Lax641446.RowElimination
section
namespace Lax641446.RowElimination

abbrev Row (F : Type) (m : ℕ) := Fin m → F

variable {F : Type} [Field F] {m n : ℕ}

variable [DecidableEq F]

end Lax641446.RowElimination
end

-- Lax641446.RowNormalization
section
namespace Lax641446.RowNormalization

open Lax641446.RowElimination

variable {F : Type} [Field F] [DecidableEq F] {m : ℕ}

def first (B : List (Row F m)) :=
  (List.finRange m).find? fun j => B.any (fun x => decide (x j ≠ 0))

end Lax641446.RowNormalization
end
