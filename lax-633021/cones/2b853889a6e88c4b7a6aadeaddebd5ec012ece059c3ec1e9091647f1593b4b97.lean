-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Finset.Card

-- Lax633021.RoutingNormalization
section
namespace Lax633021.RoutingNormalization

open scoped Classical

def IsUniquePair {n q : ℕ} (E : Fin n → Fin n → Fin q → Prop) : Prop :=
  ∀ i u v u' v', E u v i → E u' v' i → u = u' ∧ v = v'

end Lax633021.RoutingNormalization
end
