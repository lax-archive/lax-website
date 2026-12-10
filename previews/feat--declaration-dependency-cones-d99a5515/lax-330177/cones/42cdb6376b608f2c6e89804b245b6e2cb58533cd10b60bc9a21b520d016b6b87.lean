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

abbrev simultaneousChain : Graph 3 where
  lifetime := 1
  edge _ u v := (u = 0 ∧ v = 1) ∨ (u = 1 ∧ v = 2)
  loopless := by intro t u; fin_cases u <;> decide

end

end Lax330177.Examples
end

-- Lax330177.SimpleSeparation
section
namespace Lax330177.SimpleSeparation

open Lax330177.Representations

open Lax330177.Settings

open Lax330177.Paths

open Lax330177.Examples

axiom simple_separation : IsSimple simultaneousChain ∧ ¬ IsProper .directed simultaneousChain ∧ Reaches simultaneousChain .nonstrict 0 2 ∧ ¬ Reaches simultaneousChain .strict 0 2

end Lax330177.SimpleSeparation
end
