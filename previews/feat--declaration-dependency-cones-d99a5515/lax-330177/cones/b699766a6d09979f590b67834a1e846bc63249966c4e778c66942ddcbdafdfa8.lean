-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Order.Filter.Extr

-- Lax330177.Representations
section
namespace Lax330177.Representations.Direction
end Lax330177.Representations.Direction

namespace Lax330177.Representations.EventStream
end Lax330177.Representations.EventStream

namespace Lax330177.Representations.LabeledGraph
end Lax330177.Representations.LabeledGraph

namespace Lax330177.Representations.TimeLE
end Lax330177.Representations.TimeLE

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

def Feasible {k : ℕ} (time duration : Fin k → ℕ) : Prop :=
  ∀ i j, i < j → time i + duration i ≤ time j

def DurationPath {n k} (G : Graph n) (δ : Fin G.lifetime → Fin n → Fin n → ℕ)
    (x : Fin (k+1) → Fin n) (t : Fin k → Fin G.lifetime) : Prop :=
  Function.Injective x ∧ (∀ i, G.edge (t i) (x i.castSucc) (x i.succ)) ∧
    Feasible (fun i => (t i).val) (fun i => δ (t i) (x i.castSucc) (x i.succ))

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

structure Candidate where
  hops : ℕ
  vertex : Fin (hops+1) → Fin n
  time : Fin hops → Fin G.lifetime
  feasible : DurationPath G q.transit vertex time
  starts : vertex 0 = q.source
  ends : vertex (Fin.last hops) = q.target
  departure : ℕ
  arrival : ℕ
  released : q.release ≤ departure
  inOrder : departure ≤ arrival
  onTime : arrival ≤ q.deadline
  first : ∀ h : 0 < hops, departure = (time ⟨0,h⟩).val
  last : ∀ h : 0 < hops,
    let i : Fin hops := ⟨hops-1, by omega⟩
    arrival = (time i).val + q.transit (time i) (vertex i.castSucc) (vertex i.succ)
  instantaneous : hops = 0 → departure = arrival

variable {q}

def Candidate.elapsed (p : Candidate q) := p.arrival - p.departure

def Candidate.waiting (p : Candidate q) : ℕ :=
  ∑ i : Fin p.hops, if h : i.val + 1 < p.hops then
    (p.time ⟨i.val+1,h⟩).val - ((p.time i).val + q.transit (p.time i) (p.vertex i.castSucc) (p.vertex i.succ))
  else 0

def Shortest (p : Candidate q) := IsMinOn Candidate.hops Set.univ p

def Fastest (p : Candidate q) := IsMinOn Candidate.elapsed Set.univ p

def Foremost (p : Candidate q) := IsMinOn Candidate.arrival Set.univ p

def LatestDeparture (p : Candidate q) := IsMaxOn Candidate.departure Set.univ p

def MinimumWaiting (p : Candidate q) := IsMinOn Candidate.waiting Set.univ p

end Lax330177.OptimalPaths
end

-- Lax330177.OptimaExist
section
namespace Lax330177.OptimaExist

open Lax330177.Representations Lax330177.Durations

open Lax330177.OptimalPaths

variable {n : ℕ} {G : Graph n} {q : Query G}

axiom optima_exist (h : Nonempty (Candidate q)) :
    (∃ p : Candidate q, Shortest p) ∧ (∃ p : Candidate q, Fastest p) ∧
    (∃ p : Candidate q, Foremost p) ∧ (∃ p : Candidate q, LatestDeparture p) ∧
    (∃ p : Candidate q, MinimumWaiting p)

end Lax330177.OptimaExist
end
