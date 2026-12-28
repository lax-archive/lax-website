-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Order.Lattice.Nat

-- Lax560391.CochromaticPartition
section
namespace Lax560391.CochromaticPartition

structure CochromaticPartition {V : Type} (G : SimpleGraph V) (k : ℕ) where
  part : V → Fin k
  homogeneous : ∀ i,
    (∀ u v, u ≠ v → part u = i → part v = i → G.Adj u v) ∨
    (∀ u v, part u = i → part v = i → ¬ G.Adj u v)

end Lax560391.CochromaticPartition
end

-- Lax560391.CochromaticNumber
section
namespace Lax560391.CochromaticNumber

/-- A partition into at most `k` cliques or independent sets. Empty labels
are allowed and do not affect the minimum. -/
def HasCochromaticNumberAtMost {V : Type} (G : SimpleGraph V) (k : ℕ) : Prop :=
  Nonempty (Lax560391.CochromaticPartition.CochromaticPartition G k)

noncomputable def cochromaticNumber {V : Type} [Fintype V] [DecidableEq V]
    (G : SimpleGraph V) : ℕ :=
  sInf {k | HasCochromaticNumberAtMost G k}

end Lax560391.CochromaticNumber
end
