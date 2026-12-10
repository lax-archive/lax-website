-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax330177.Representations
section
namespace Lax330177.Representations.Direction
end Lax330177.Representations.Direction

namespace Lax330177.Representations.EventStream
end Lax330177.Representations.EventStream

namespace Lax330177.Representations.LabeledGraph
end Lax330177.Representations.LabeledGraph

namespace Lax330177.Representations.ValidDirection
end Lax330177.Representations.ValidDirection

namespace Lax330177.Representations.toLabels
end Lax330177.Representations.toLabels

namespace Lax330177.Representations.Direction.directed
end Lax330177.Representations.Direction.directed

namespace Lax330177.Representations.Direction.undirected
end Lax330177.Representations.Direction.undirected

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

def TimeLE (mode : TraversalMode) (a b : ℕ) : Prop :=
  match mode with
  | .strict => a < b
  | .nonstrict => a ≤ b

end

end Lax330177.Representations
end

-- Lax330177.Settings
section
namespace Lax330177.Settings.InterpretedGraph
end Lax330177.Settings.InterpretedGraph

namespace Lax330177.Settings.SameStaticEdge
end Lax330177.Settings.SameStaticEdge

namespace Lax330177.Settings.Setting
end Lax330177.Settings.Setting

namespace Lax330177.Settings

open Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

end

end Lax330177.Settings
end

-- Lax330177.Paths
section
namespace Lax330177.Paths.Walk.IsCycle
end Lax330177.Paths.Walk.IsCycle

namespace Lax330177.Paths

open Lax330177.Representations

open Lax330177.Settings

noncomputable section

attribute [local instance] Classical.propDecidable

structure Walk {n : ℕ} (G : Graph n) (mode : TraversalMode) (k : ℕ) where
  vertex : Fin (k + 1) → Fin n
  time : Fin k → Fin G.lifetime
  available : ∀ i, G.edge (time i) (vertex i.castSucc) (vertex i.succ)
  ordered : ∀ i j, i < j → TimeLE mode (time i).val (time j).val

namespace Walk

variable {n k : ℕ} {G : Graph n} {mode : TraversalMode}

def start (w : Walk G mode k) := w.vertex 0

def finish (w : Walk G mode k) := w.vertex (Fin.last k)

def IsPath (w : Walk G mode k) : Prop := Function.Injective w.vertex

end Walk

def Reaches {n : ℕ} (G : Graph n) (mode : TraversalMode) (u v : Fin n) : Prop :=
  ∃ k, ∃ w : Walk G mode k, w.IsPath ∧ w.start = u ∧ w.finish = v

end

end Lax330177.Paths
end

-- Lax330177.Examples
section
namespace Lax330177.Examples

open Lax330177.Representations

open Lax330177.Settings

open Lax330177.Paths

noncomputable section

attribute [local instance] Classical.propDecidable

abbrev repeatedEdge : Graph 2 where
  lifetime := 2
  edge _ u v := u ≠ v
  loopless := by intro _ _ h; exact h rfl

def bounce : Walk repeatedEdge .strict 2 where
  vertex := ![0, 1, 0]
  time := id
  available := by intro i; fin_cases i <;> decide
  ordered := by intro i j h; exact h

abbrev backwardsChain : Graph 3 where
  lifetime := 2
  edge t u v :=
    (t = 1 ∧ ((u = 0 ∧ v = 1) ∨ (u = 1 ∧ v = 0))) ∨
    (t = 0 ∧ ((u = 1 ∧ v = 2) ∨ (u = 2 ∧ v = 1)))
  loopless := by intro t u; fin_cases t <;> fin_cases u <;> decide

end

end Lax330177.Examples
end

-- Lax330177.ChainFailure
section
namespace Lax330177.ChainFailure

open Lax330177.Representations

open Lax330177.Settings

open Lax330177.Paths

open Lax330177.Examples

axiom chain_failure (m : TraversalMode) : ¬ (∀ u v z, Reaches backwardsChain m u v → Reaches backwardsChain m v z → Reaches backwardsChain m u z)

end Lax330177.ChainFailure
end
