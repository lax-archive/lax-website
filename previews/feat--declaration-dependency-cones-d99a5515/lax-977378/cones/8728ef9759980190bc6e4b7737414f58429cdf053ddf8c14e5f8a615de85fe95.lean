-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Order.Monotone.Basic

-- Lax977378.Blocks
section
namespace Lax977378.Blocks

structure Partition (V I : Type) [LinearOrder V] [LinearOrder I] where
  block : V → I
  monotone : Monotone block
  first : I → V
  last : I → V
  first_mem : ∀ i, block (first i) = i
  last_mem : ∀ i, block (last i) = i
  first_le : ∀ v, first (block v) ≤ v
  le_last : ∀ v, v ≤ last (block v)

end Lax977378.Blocks
end

-- Lax977378.Endpoints
section
namespace Lax977378.Endpoints

open Lax977378.Blocks

axiom admissible {n m : Nat} (block : Fin n → Fin m) (first last : Fin m → Fin n)
    (hf : ∀ i, block (first i) = i) (hl : ∀ i, block (last i) = i)
    (singleton : ∀ i, first i = last i → ∀ x, block x = i → x = first i) :
    ∃ a : LinearOrder (Fin n), ∃ P : @Partition (Fin n) (Fin m) a inferInstance,
      P.block = block ∧ P.first = first ∧ P.last = last

end Lax977378.Endpoints
end
