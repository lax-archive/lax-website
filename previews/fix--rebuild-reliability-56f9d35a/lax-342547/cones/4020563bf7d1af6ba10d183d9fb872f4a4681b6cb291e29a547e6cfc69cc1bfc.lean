-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Field
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.List
import Mathlib.Data.Finset.Max
import Mathlib.Data.List.Sort
import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.BilinearForm.Properties
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.Rank
import Mathlib.LinearAlgebra.Pi
import Mathlib.LinearAlgebra.Prod
import Mathlib.Tactic

-- Lax342547.GreedySpans
section
namespace Lax342547.GreedySpans
end Lax342547.GreedySpans
end

-- Lax342547.GreedyTails
section
namespace Lax342547.GreedyTails
end Lax342547.GreedyTails
end

-- Lax342547.CoverProjection
section
namespace Lax342547.CoverProjection

open Lax342547.GreedySpans

open scoped BigOperators

noncomputable def projection {K V W : Type} [Field K] [AddCommGroup V] [Module K V]
    [AddCommGroup W] [Module K W] (M : V →ₗ[K] W)
    (S : Submodule K W) (T : Submodule K (Module.Dual K V)) :
    T.dualCoannihilator →ₗ[K] (W ⧸ S) := S.mkQ.comp (M.comp T.dualCoannihilator.subtype)

end Lax342547.CoverProjection
end

-- Lax342547.NoCoverCertificate
section
namespace Lax342547.NoCoverCertificate

open Lax342547.GreedySpans Lax342547.GreedyTails Lax342547.CoverProjection

open scoped BigOperators

axiom low_rank_cover_certificate {K V W ι : Type} [Field K] [Fintype ι] [DecidableEq ι]
    [AddCommGroup V] [Module K V] [AddCommGroup W] [Module K W]
    [FiniteDimensional K V] [FiniteDimensional K W]
    (M : ι → V →ₗ[K] W) (r : ℝ) (k n : ℕ)
    (hM : ∀ i, (Module.finrank K (LinearMap.range (M i)) : ℝ) ≤ r)
    (hcard : Fintype.card ι = 2^k) (hnk : n ≤ k) (hn : 16*r < n)
    (hlow : (Module.finrank K (LinearMap.range (∑ i, M i)) : ℝ) < (2^(k-n) : ℝ)/4) :
    ∃ E J : Finset ι, Disjoint E J ∧ 2^(k-n) ≤ J.card ∧
      ∀ j ∈ J, projection (M j) (E.sup (fun i => LinearMap.range (M i)))
        (E.sup (fun i => LinearMap.range (M i).dualMap)) = 0

end Lax342547.NoCoverCertificate
end
