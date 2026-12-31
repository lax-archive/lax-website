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
end Lax633021.WeightedEntropy
end

-- Lax633021.WeightedConditioning
section
namespace Lax633021.WeightedConditioning

open Lax633021.Entropy WeightedEntropy

variable {n : ℕ}

noncomputable def joint (ω : Fin n → ℝ) (η : Finset (Fin n) → ℝ)
    (κ : ℝ) (D : Finset (Fin n)) (u v : Fin n) : ℝ :=
  ω u * ω v * η (insert u (insert v D)) / (κ ^ 2 * η D)

end Lax633021.WeightedConditioning
end
