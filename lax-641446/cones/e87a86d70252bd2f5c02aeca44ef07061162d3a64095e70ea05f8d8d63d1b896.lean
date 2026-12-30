-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.LinearAlgebra.Charpoly.BaseChange
import Mathlib.RingTheory.AdjoinRoot
import Mathlib.RingTheory.Norm.Basic

-- Lax641446.TowerFiber
section
namespace Lax641446.TowerFiber

open Polynomial TensorProduct

open scoped TensorProduct

noncomputable section

axiom norm {R S T : Type} [CommRing R] [CommRing S] [CommRing T] [Algebra R S] [Algebra R T]
    [Module.Free R S] [Module.Finite R S] (x : S) :
    Algebra.norm T (1 ⊗ₜ[R] x : T ⊗[R] S)=algebraMap R T (Algebra.norm R x)

end

end Lax641446.TowerFiber
end
