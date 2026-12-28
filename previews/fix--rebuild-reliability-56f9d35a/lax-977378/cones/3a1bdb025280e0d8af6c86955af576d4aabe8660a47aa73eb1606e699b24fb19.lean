-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic

-- Lax977378.Separation
section
namespace Lax977378.Separation

axiom extendColouring {V : Type} [Fintype V] [DecidableEq V] (nb : V → Finset V)
    (symm : ∀ x y, x ∈ nb y → y ∈ nb x) (loopless : ∀ x, x ∉ nb x)
    (q : Nat) (bound : ∀ x, (nb x).card < q) (P : Finset V) (colour : V → Fin q)
    (proper : ∀ x ∈ P, ∀ y ∈ P, y ∈ nb x → colour x ≠ colour y) :
    ∃ κ : V → Fin q, (∀ x ∈ P, κ x = colour x) ∧ ∀ x y, y ∈ nb x → κ x ≠ κ y

end Lax977378.Separation
end
