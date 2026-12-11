-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329.Instances
end Lax956329.Instances
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy

open Instances Lax434930.PolynomialTime

abbrev Owner (m : ℕ) := Fin m × Fin m

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.Amplification
section
namespace Lax956329.Amplification
end Lax956329.Amplification
end

-- Lax956329.OneRound
section
namespace Lax956329.OneRound

open Hierarchy Amplification Instances Lax434930.PolynomialTime

/-- A modular shear with a constant translation in the first coordinate. -/
def shear (m : ℕ) [NeZero m] (k c : ℕ) : Equiv.Perm (Owner m) where
  toFun z := (z.1+Fin.ofNat m (k*z.2.val+c),z.2)
  invFun z := (z.1-Fin.ofNat m (k*z.2.val+c),z.2)
  left_inv z := Prod.ext (add_sub_cancel_right ..) rfl
  right_inv z := Prod.ext (sub_add_cancel ..) rfl

def vertical (m : ℕ) [NeZero m] (k c : ℕ) : Equiv.Perm (Owner m) :=
  ((Equiv.prodComm _ _).trans (shear m k c)).trans (Equiv.prodComm _ _)

end Lax956329.OneRound
end

-- Lax956329.AffineExpansion
section
namespace Lax956329.AffineExpansion

open Hierarchy OneRound

def moves (n : ℕ) (j : Fin 4) : Equiv.Perm (Owner n) :=
  if h : n=0 then Equiv.refl _ else
    letI : NeZero n := ⟨h⟩
    ![shear n 2 0,shear n 2 1,vertical n 2 0,vertical n 2 1] j

def energy {n : ℕ} (f : Owner n → ℝ) :=
  ∑ j : Fin 4, ∑ x, (f (moves n j x)-f x)^2

axiom poincare : ∃ B : ℕ, 0<B ∧ ∀ n (f : Owner n → ℝ),
    (∑ x, f x)=0 → ∑ x, (f x)^2 ≤ (B:ℝ)*energy f

end Lax956329.AffineExpansion
end
