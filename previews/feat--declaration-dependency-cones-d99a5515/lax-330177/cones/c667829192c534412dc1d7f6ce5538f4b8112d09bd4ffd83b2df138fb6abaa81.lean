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

def TimeLE (mode : TraversalMode) (a b : ℕ) : Prop :=
  match mode with
  | .strict => a < b
  | .nonstrict => a ≤ b

def ValidDirection {n : ℕ} (d : Direction) (G : Graph n) : Prop :=
  match d with
  | .directed => True
  | .undirected => IsUndirected G

end

end Lax330177.Representations
end

-- Lax330177.Settings
section
namespace Lax330177.Settings.SameStaticEdge
end Lax330177.Settings.SameStaticEdge

namespace Lax330177.Settings

open Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

def IsSimple {n : ℕ} (G : Graph n) : Prop :=
  ∀ u v t s, G.edge t u v → G.edge s u v → t = s

def IsProper {n : ℕ} (d : Direction) (G : Graph n) : Prop :=
  ValidDirection d G ∧ ∀ t u v w, G.edge t u v → G.edge t v w → u = w

structure Setting where
  direction : Direction
  mode : TraversalMode
  requireSimple : Bool := false
  requireProper : Bool := false

def Setting.Admits {n : ℕ} (s : Setting) (G : Graph n) : Prop :=
  ValidDirection s.direction G ∧ (s.requireSimple = true → IsSimple G) ∧
    (s.requireProper = true → IsProper s.direction G)

structure InterpretedGraph (n : ℕ) (s : Setting) where
  graph : Graph n
  admitted : s.Admits graph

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

def IsPath (w : Walk G mode k) : Prop := Function.Injective w.vertex

end Walk

abbrev TemporalPath {n} (G : Graph n) (m : TraversalMode) (k : ℕ) := {w : Walk G m k // w.IsPath}

def bidirect {n} {s : Setting} (G : InterpretedGraph n s) :
    InterpretedGraph n { s with direction := .directed } where
  graph := G.graph
  admitted := ⟨trivial, G.admitted.2.1, fun h => ⟨trivial, (G.admitted.2.2 h).2⟩⟩

end

end Lax330177.Paths
end

-- Lax330177.BidirectPaths
section
namespace Lax330177.BidirectPaths

open Lax330177.Representations

open Lax330177.Settings

open Lax330177.Paths

axiom bidirect_paths {n s} (G : InterpretedGraph n s) (_ : s.direction = .undirected) (k : ℕ) : TemporalPath (bidirect G).graph s.mode k = TemporalPath G.graph s.mode k

end Lax330177.BidirectPaths
end
