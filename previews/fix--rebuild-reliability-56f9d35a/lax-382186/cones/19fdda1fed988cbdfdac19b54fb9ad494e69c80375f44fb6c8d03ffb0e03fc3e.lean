-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Algebra.Defs
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Ring.Rat

-- Lax382186.Embeddings
section
namespace Lax382186.Embeddings

variable (S : Type) [CommSemiring S]

/-- `S` embeds into a field of characteristic `0`. -/
def EmbedsIntoCharZeroField : Prop :=
  ∃ (K : Type) (_ : Field K) (_ : CharZero K) (f : S →+* K), Function.Injective f

end Lax382186.Embeddings
end
