-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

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

axiom interval {V I L : Type} [LinearOrder V] [LinearOrder I] (P : Partition V I)
    (label : I → L) (a b : V) (hab : P.block a < P.block b) (l : L) :
    (∃ x, a < x ∧ x < b ∧ label (P.block x) = l) ↔
    (∃ i, P.block a < i ∧ i < P.block b ∧ label i = l) ∨
    (a ≠ P.last (P.block a) ∧ label (P.block a) = l) ∨
    (b ≠ P.first (P.block b) ∧ label (P.block b) = l)

end Lax977378.Blocks
end
