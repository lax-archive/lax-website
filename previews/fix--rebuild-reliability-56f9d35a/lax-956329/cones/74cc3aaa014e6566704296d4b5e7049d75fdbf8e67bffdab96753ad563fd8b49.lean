-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.Card

-- Lax956329.EqualityTests
section
namespace Lax956329.EqualityTests

variable {V C : Type} [Fintype V] [DecidableEq C] {d : ℕ}

def colorClass (color : V → C) (c : C) : Finset V := Finset.univ.filter fun x => color x = c

def boundary [DecidableEq V] (move : Fin d → Equiv.Perm V) (S : Finset V) : ℕ :=
  ∑ i, (S.filter fun x => move i x ∉ S).card

def failures (move : Fin d → Equiv.Perm V) (color : V → C) : ℕ :=
  ∑ i, (Finset.univ.filter fun x => color x ≠ color (move i x)).card

axiom plurality [Fintype C] [DecidableEq V] (move : Fin d → Equiv.Perm V) (color : V → C)
    (w : C) (largest : ∀ c, (colorClass color c).card ≤ (colorClass color w).card)
    (P Q : ℕ) (expand : ∀ S : Finset V, 2*S.card ≤ Fintype.card V →
      P*S.card ≤ Q*boundary move S) :
    P*(Finset.univ.filter fun x => color x ≠ w).card ≤ Q*failures move color

end Lax956329.EqualityTests
end
