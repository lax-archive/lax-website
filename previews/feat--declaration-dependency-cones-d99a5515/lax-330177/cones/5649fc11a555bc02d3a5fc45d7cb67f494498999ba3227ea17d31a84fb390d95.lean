-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax330177.Representations
section
namespace Lax330177.Representations.EventStream
end Lax330177.Representations.EventStream

namespace Lax330177.Representations.LabeledGraph
end Lax330177.Representations.LabeledGraph

namespace Lax330177.Representations.ValidDirection
end Lax330177.Representations.ValidDirection

namespace Lax330177.Representations.toLabels
end Lax330177.Representations.toLabels

namespace Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

/-- A finite temporal graph with exactly `n` vertices. -/
structure Graph (n : ℕ) where
  lifetime : ℕ
  edge : Fin lifetime → Fin n → Fin n → Prop
  loopless : ∀ t u, ¬ edge t u u

inductive Direction where
  | directed | undirected
  deriving DecidableEq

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

namespace Lax330177.Settings.Setting
end Lax330177.Settings.Setting

namespace Lax330177.Settings

open Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

/-- Identity of the static edge, respecting the selected direction convention. -/
def SameStaticEdge (d : Direction) {n : ℕ} (u v x y : Fin n) : Prop :=
  match d with
  | .directed => u = x ∧ v = y
  | .undirected => (u = x ∧ v = y) ∨ (u = y ∧ v = x)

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

def IsStaticEdgeTrail (d : Direction) (w : Walk G mode k) : Prop :=
  ∀ i j : Fin k, SameStaticEdge d (w.vertex i.castSucc) (w.vertex i.succ)
    (w.vertex j.castSucc) (w.vertex j.succ) → i = j

def IsTemporalEdgeTrail (d : Direction) (w : Walk G mode k) : Prop :=
  ∀ i j : Fin k, SameStaticEdge d (w.vertex i.castSucc) (w.vertex i.succ)
    (w.vertex j.castSucc) (w.vertex j.succ) → w.time i = w.time j → i = j

end Walk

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

end

end Lax330177.Examples
end

-- Lax330177.TrailSeparation
section
namespace Lax330177.TrailSeparation

open Lax330177.Representations

open Lax330177.Settings Lax330177.Paths

open Lax330177.Examples

variable {n k : ℕ} {G : Graph n} {mode : TraversalMode}

axiom trail_separation : bounce.IsTemporalEdgeTrail .undirected ∧ ¬ bounce.IsStaticEdgeTrail .undirected

end Lax330177.TrailSeparation
end
