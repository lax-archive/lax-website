-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic

-- Lax641446.TowerDescent
section
namespace Lax641446.TowerDescent

noncomputable section

variable {F K : Type} [Field F] [Field K] [Algebra F K]

def extend (F K : Type) [Field F] [Field K] [Algebra F K] (m : ℕ) : (Fin m → F) →ₗ[F] (Fin m → K) :=
  LinearMap.pi (fun i => (Algebra.linearMap F K).comp (LinearMap.proj i))

def rational (F : Type) [Field F] {K : Type} [Field K] [Algebra F K] {m : ℕ} (W : Submodule K (Fin m → K)) :
    Submodule F (Fin m → F) := (W.restrictScalars F).comap (extend F K m)

axiom dimension [Fintype F] {m : ℕ} (W : Submodule K (Fin m → K))
    (stable : ∀ x∈W, (fun i => (x i)^(Fintype.card F))∈W) :
    Module.finrank F (rational F W)=Module.finrank K W

end

end Lax641446.TowerDescent
end
