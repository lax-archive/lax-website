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

namespace Lax330177.Representations.TimeLE
end Lax330177.Representations.TimeLE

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

/-- Symmetric snapshots represent undirected edges. -/
def IsUndirected {n : ℕ} (G : Graph n) : Prop :=
  ∀ t u v, G.edge t u v ↔ G.edge t v u

inductive Direction where
  | directed | undirected
  deriving DecidableEq

inductive TraversalMode where
  | strict | nonstrict
  deriving DecidableEq

def ValidDirection {n : ℕ} (d : Direction) (G : Graph n) : Prop :=
  match d with
  | .directed => True
  | .undirected => IsUndirected G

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

def IsSimple {n : ℕ} (G : Graph n) : Prop :=
  ∀ u v t s, G.edge t u v → G.edge s u v → t = s

def IsProper {n : ℕ} (d : Direction) (G : Graph n) : Prop :=
  ValidDirection d G ∧ ∀ t u v w, G.edge t u v → G.edge t v w → u = w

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

namespace Walk

variable {n k : ℕ} {G : Graph n} {mode : TraversalMode}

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

end

end Lax330177.Examples
end

-- Lax330177.ProperSeparation
section
namespace Lax330177.ProperSeparation

open Lax330177.Representations

open Lax330177.Settings

open Lax330177.Paths

open Lax330177.Examples

axiom proper_separation : IsProper .undirected repeatedEdge ∧ ¬ IsSimple repeatedEdge ∧ IsProper .directed repeatedEdge

end Lax330177.ProperSeparation
end
