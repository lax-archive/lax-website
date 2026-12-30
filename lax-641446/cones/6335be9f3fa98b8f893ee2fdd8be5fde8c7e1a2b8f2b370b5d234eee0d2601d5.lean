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

def component {I : Type} (S : I → Type) [∀ i, CommRing (S i)] (p : Polynomial (∀ i, S i)) (i : I) :=
  p.map (Pi.evalRingHom S i)

end

end Lax641446.TowerFiber
end
