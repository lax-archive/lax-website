-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.CharP.Two
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Discriminant
import Mathlib.RingTheory.Norm.Transitivity

-- Lax641446.TowerTrace
section
namespace Lax641446.TowerTrace

open scoped Classical

noncomputable section

variable {R S T I J : Type} [CommRing R] [CommRing S] [CommRing T]
    [Algebra R S] [Algebra S T] [Algebra R T] [IsScalarTower R S T] [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]

axiom additive {F : Type} [Field F] [CharP F 2] (s : ℕ) (positive : 0<s) (u : F)
    (irr : Irreducible ((Polynomial.X ^ (2^s)) + Polynomial.X - Polynomial.C u)) :
    Algebra.discr F (AdjoinRoot.powerBasis irr.ne_zero).basis = 1

end

end Lax641446.TowerTrace
end
