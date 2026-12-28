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

/-- `S` embeds into a commutative ring. -/
def EmbedsIntoRing : Prop :=
  ∃ (R : Type) (_ : CommRing R) (f : S →+* R), Function.Injective f

end Lax382186.Embeddings
end

-- Lax382186.SemiringProperties
section
namespace Lax382186.SemiringProperties

variable (S : Type) [CommSemiring S]

/-- The additive monoid of `S` is cancellative. -/
def Cancellative : Prop :=
  ∀ a b c : S, a + c = b + c → a = b

end Lax382186.SemiringProperties
end

-- Lax382186.EmbeddingCharacterisations
section
namespace Lax382186.EmbeddingCharacterisations

open Lax382186.SemiringProperties Lax382186.Embeddings

variable (S : Type) [CommSemiring S] [Nontrivial S]

/-- Item 1. -/
axiom cancellative_iff : Cancellative S ↔ EmbedsIntoRing S

end Lax382186.EmbeddingCharacterisations
end
