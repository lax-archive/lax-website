-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic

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
