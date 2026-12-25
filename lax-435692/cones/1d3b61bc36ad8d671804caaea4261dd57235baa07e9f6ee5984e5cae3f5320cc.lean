-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Complex.Basic
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Fin
import Mathlib.Data.Nat.Factorial.Basic

-- Lax435692.SmallSolution
section
namespace Lax435692.SmallSolution

variable {α β : Type} [Fintype β]

axiom minors {B : ℕ} (a : β → α → ℤ) (b : α → ℤ)
    (ha : ∀ j i, (a j i).natAbs ≤ B) (hb : ∀ i, (b i).natAbs ≤ B)
    (h : ∃ x : β → ℂ, ∀ i, (b i : ℂ) = ∑ j, x j * (a j i : ℂ)) :
    ∃ (r : ℕ) (c : Fin r → β) (z : ℤ) (w : Fin r → ℤ), r ≤ Fintype.card β ∧
      z ≠ 0 ∧ (∀ j, (w j).natAbs ≤ r.factorial * B^r) ∧
      ∀ i, z * b i = ∑ j, w j * a (c j) i

end Lax435692.SmallSolution
end
