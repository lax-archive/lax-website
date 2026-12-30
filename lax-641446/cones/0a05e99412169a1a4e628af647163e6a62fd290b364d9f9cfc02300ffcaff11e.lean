-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Data.Nat.Log
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.GroupTheory.Index

-- Lax641446.TowerAlgorithmBounds
section
namespace Lax641446.TowerAlgorithmBounds

def monomialShift (r n N : ℕ) := (n+2)*r*N^2

def window (r n N : ℕ) := (2*N-1)*monomialShift r n N+(r+1)

def finalPrecision (c r n N : ℕ) := c*(window r n N+(r+1)+(n+2))*N^2

def backward (K H D initial : ℕ) : ℕ → ℕ
  | 0 => initial
  | steps+1 => K*(backward K H D initial steps+K+H+D)

axiom precision (r n a c : ℕ) (base : 2≤r) (coefficient : 1≤c)
    (exponent : c*(6*r+4)+6≤a) :
    let N := r^n
    let K := (2*N)^a
    let H := window r n N
    let L := finalPrecision c r n N
    ∀ j≤n, backward K H (r+1) L j≤(2*N)^(3*a*(n+1)) ∧
      (2*N)^(3*a*(n+1))≤2^(12*a*r*N)

end Lax641446.TowerAlgorithmBounds
end
