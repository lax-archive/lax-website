-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Order.Filter.Extr

-- Lax330177.Representations
section
namespace Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

/-- A finite temporal graph with exactly `n` vertices. -/
structure Graph (n : ℕ) where
  lifetime : ℕ
  edge : Fin lifetime → Fin n → Fin n → Prop
  loopless : ∀ t u, ¬ edge t u u

inductive TraversalMode where
  | strict | nonstrict
  deriving DecidableEq

end

end Lax330177.Representations
end

-- Lax330177.Settings
section
namespace Lax330177.Settings

open Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

end

end Lax330177.Settings
end

-- Lax330177.Paths
section
namespace Lax330177.Paths

open Lax330177.Representations

open Lax330177.Settings

noncomputable section

attribute [local instance] Classical.propDecidable

namespace Walk

variable {n k : ℕ} {G : Graph n} {mode : TraversalMode}

end Walk

end

end Lax330177.Paths
end

-- Lax330177.Durations
section
namespace Lax330177.Durations

open Lax330177.Representations

open Lax330177.Paths

noncomputable section

attribute [local instance] Classical.propDecidable

end

end Lax330177.Durations
end

-- Lax330177.OptimalPaths
section
namespace Lax330177.OptimalPaths

open Lax330177.Representations Lax330177.Durations

structure Query {n : ℕ} (G : Graph n) where
  source : Fin n
  target : Fin n
  release : ℕ
  deadline : ℕ
  transit : Fin G.lifetime → Fin n → Fin n → ℕ

variable {n : ℕ} {G : Graph n} (q : Query G)

variable {q}

end Lax330177.OptimalPaths
end

-- Lax330177.CostExamples
section
namespace Lax330177.CostExamples

open Lax330177.Representations Lax330177.Durations Lax330177.OptimalPaths

abbrev network (shortcut : Bool) : Graph 3 where
  lifetime := 4
  edge _ u v := u.val + 1 = v.val ∨ (shortcut = true ∧ u = 0 ∧ v = 2)
  loopless := by intro t u; fin_cases u <;> simp

def query (shortcut : Bool) (c : Fin 2) : Query (network shortcut) where
  source := 0
  target := 2
  release := 0
  deadline := 3+c.val
  transit _ _ _ := c.val

end Lax330177.CostExamples
end
