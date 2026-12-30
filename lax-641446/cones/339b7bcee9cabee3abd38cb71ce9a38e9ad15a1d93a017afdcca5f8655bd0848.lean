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

def backward (K H D initial : ℕ) : ℕ → ℕ
  | 0 => initial
  | steps+1 => K*(backward K H D initial steps+K+H+D)

end Lax641446.TowerAlgorithmBounds
end
