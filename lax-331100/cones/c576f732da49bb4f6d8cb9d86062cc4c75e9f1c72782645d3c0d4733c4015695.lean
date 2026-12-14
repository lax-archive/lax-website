-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Real.Basic

-- Lax331100.Geometry
section
namespace Lax331100.Geometry

open Finset

abbrev Point := ℝ × ℝ

def orient (p q r : Point) : ℝ :=
  (q.1 - p.1) * (r.2 - p.2) - (q.2 - p.2) * (r.1 - p.1)

structure Sample (n : ℕ) where
  pt : Fin n → Point
  color : Fin n → Bool
  distinct : Function.Injective pt
  gp : ∀ i j k, i ≠ j → j ≠ k → k ≠ i → orient (pt i) (pt j) (pt k) ≠ 0

namespace Sample

variable {n : ℕ} (S : Sample n)

end Sample

end Lax331100.Geometry
end

-- Lax331100.Meetings
section
namespace Lax331100.Meetings

open Finset Geometry

variable {n : ℕ} (S : Sample n)

noncomputable def height (i : Fin n) (z : ℝ) :=
  ((S.pt i).2 - z) / (S.pt i).1

noncomputable def crossing (i j : Fin n) :=
  ((S.pt i).2 * (S.pt j).1 - (S.pt j).2 * (S.pt i).1) /
    ((S.pt j).1 - (S.pt i).1)

noncomputable def rank (F : Finset (Fin n)) (z t : ℝ) : ℕ := by
  classical
  exact (F.filter fun i => height S i z < t).card

noncomputable def position (A B : Finset (Fin n)) (e : Fin n × Fin n) : ℕ × ℕ :=
  let z := crossing S e.1 e.2
  let t := height S e.1 z
  (rank S A z t, rank S B z t)

axiom rank_grid (A B : Finset (Fin n)) (ha : ∀ i ∈ A, (S.pt i).1 < 0)
    (hb : ∀ j ∈ B, 0 < (S.pt j).1) :
    Set.BijOn (position S A B) (↑(A ×ˢ B)) (↑(range A.card ×ˢ range B.card))

end Lax331100.Meetings
end
