-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.Hull
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.List.FinRange
import Mathlib.Data.List.Sublists
import Mathlib.Data.Nat.Log
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Real.Basic

-- Lax633021.LinearRelaxation
section
namespace Lax633021.LinearRelaxation
end Lax633021.LinearRelaxation
end

-- Lax633021.Entropy
section
namespace Lax633021.Entropy
end Lax633021.Entropy
end

-- Lax633021.HeavyConditioning
section
namespace Lax633021.HeavyConditioning
end Lax633021.HeavyConditioning
end

-- Lax633021.RationalConditioning
section
namespace Lax633021.RationalConditioning
end Lax633021.RationalConditioning
end

-- Lax633021.HeavyRationalConditioning
section
namespace Lax633021.HeavyRationalConditioning

open LinearRelaxation Entropy RationalConditioning HeavyConditioning

def rationalFloor (n p : ℕ) : ℚ := 1 / (2 * (n : ℚ) * p * ((Nat.log2 n : ℚ) + 1))

end Lax633021.HeavyRationalConditioning
end
