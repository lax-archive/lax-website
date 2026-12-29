-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Log
import Mathlib.Data.Real.Basic

-- Lax490680.Coding
section
namespace Lax490680.Coding

open Finset

open scoped Classical

abbrev Clause (B : Type) := Fin 3 → B × Bool

def Holds {B : Type} (m : B → Bool) (q : Clause B) : Prop :=
  ∃ j, m (q j).1 = (q j).2

end Lax490680.Coding
end
