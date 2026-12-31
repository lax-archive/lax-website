-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.LinearAlgebra.Lagrange

-- Lax633021.TensorTest
section
namespace Lax633021.TensorTest

open Polynomial

open scoped Classical

abbrev Grid (X : Type) : ℕ → Type
  | 0 => Unit
  | d+1 => X × Grid X d

instance gridFintype (X : Type) [Fintype X] : (d : ℕ) → Fintype (Grid X d)
  | 0 => inferInstanceAs (Fintype Unit)
  | d+1 => @instFintypeProd X (Grid X d) _ (gridFintype X d)

variable {X K : Type} [Field K] {d : ℕ}

variable [Fintype X]

end Lax633021.TensorTest
end
