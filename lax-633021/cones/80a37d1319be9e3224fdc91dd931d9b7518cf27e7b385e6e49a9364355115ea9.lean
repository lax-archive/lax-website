-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax633021.Entropy
section
namespace Lax633021.Entropy
end Lax633021.Entropy
end

-- Lax633021.WeightedEntropy
section
namespace Lax633021.WeightedEntropy

open Lax633021.Entropy

noncomputable def edgeProbability {n : ℕ} (G : SimpleGraph (Fin n)) [DecidableRel G.Adj]
    (q : Fin n → Fin n → ℝ) : ℝ :=
  ∑ v, ∑ u, if G.Adj u v then q u v else 0

end Lax633021.WeightedEntropy
end
