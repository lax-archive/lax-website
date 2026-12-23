-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Algebra.Defs
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic
import Mathlib.Algebra.CharZero.Defs
import Mathlib.Algebra.Field.Defs
import Mathlib.Algebra.Ring.Defs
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

-- Lax382186.SemiringProperties
section
namespace Lax382186.SemiringProperties

variable (S : Type) [CommSemiring S]

/-- The multiset power sum property: any two distinct finite multisets of
elements of `S` differ in the sum of their `k`-th powers for some `k`. -/
def MultisetPowerSumProperty : Prop :=
  ∀ A B : Multiset S, A ≠ B → ∃ k : ℕ, (A.map (· ^ k)).sum ≠ (B.map (· ^ k)).sum

end Lax382186.SemiringProperties
end

-- Lax382186.EmbeddingCharacterisations
section
namespace Lax382186.EmbeddingCharacterisations

open Lax382186.SemiringProperties Lax382186.Embeddings

variable (S : Type) [CommSemiring S] [Nontrivial S]

/-- Item 3. -/
axiom powerSumProperty_iff :
    MultisetPowerSumProperty S ↔ EmbedsIntoCharZeroField S

end Lax382186.EmbeddingCharacterisations
end
