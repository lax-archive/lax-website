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

axiom windows (r n c : ℕ) (base : 2≤r) :
    let N := r^n
    monomialShift r n N≤2*r*N^3 ∧ window r n N≤(5*r+1)*N^4 ∧
      finalPrecision c r n N≤c*(6*r+4)*N^6

end Lax641446.TowerAlgorithmBounds
end
