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

axiom constant_roots {k : Type} [Field k] [CharP k 2] (s e : ℕ) (x : k)
    (fixed : (x^(2^s)+x)^((2^s)^e)=x^(2^s)+x) :
    x^(((2^s)^e)^2)=x

end Lax641446.TowerAlgorithmBounds
end
