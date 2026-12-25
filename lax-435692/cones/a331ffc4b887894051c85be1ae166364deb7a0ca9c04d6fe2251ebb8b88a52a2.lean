-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.PDeriv
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.LocalExtr.Rolle
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.Convex.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.List.Sort
import Mathlib.RingTheory.Ideal.Colon
import Mathlib.RingTheory.Ideal.Operations
import Mathlib.RingTheory.Noetherian.Defs
import Mathlib.RingTheory.Polynomial.Basic

-- Lax435692.RationalSystem
section
namespace Lax435692.RationalSystem

open MvPolynomial

abbrev Param (n d m : ℕ) := (Fin (d+1) × Fin n × Fin n) ⊕ Fin m

abbrev Coeff (n d m : ℕ) := MvPolynomial (Option (Param n d m)) ℂ

abbrev Rows (n d m : ℕ) := Fin n → Fin n → Coeff n d m

variable {n d m : ℕ}

noncomputable def den (n d m : ℕ) : Coeff n d m :=
  ∏ j : Fin m, (X none - X (some (.inr j)))

noncomputable def numerator (n d m : ℕ) : Rows n d m :=
  fun i j => ∑ k : Fin (d+1), X (some (.inl (k,i,j))) * X none ^ k.val

noncomputable def rows (n d m : ℕ) : ℕ → Rows n d m
  | 0 => fun i j => if i = j then 1 else 0
  | k+1 => fun i j =>
    den n d m * pderiv none (rows n d m k i j) +
    (∑ l, rows n d m k i l * numerator n d m l j) -
    k * pderiv none (den n d m) * rows n d m k i j

def Relation (k : ℕ) (c : Fin (k+1) → Coeff n d m) : Prop :=
  rows n d m (k+1) = ∑ j, c j • rows n d m j

end Lax435692.RationalSystem
end

-- Lax435692.Elimination
section
namespace Lax435692.Elimination

open RationalSystem

variable {n d m : ℕ}

axiom finite (n d m : ℕ) : ∃ k, ∃ c : Fin (k+1) → Coeff n d m, Relation k c

end Lax435692.Elimination
end
