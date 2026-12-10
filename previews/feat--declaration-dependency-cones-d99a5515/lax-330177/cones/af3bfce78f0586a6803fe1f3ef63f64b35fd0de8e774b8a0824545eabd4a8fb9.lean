-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax330177.Representations
section
namespace Lax330177.Representations.Direction
end Lax330177.Representations.Direction

namespace Lax330177.Representations.LabeledGraph
end Lax330177.Representations.LabeledGraph

namespace Lax330177.Representations.TimeLE
end Lax330177.Representations.TimeLE

namespace Lax330177.Representations.TraversalMode
end Lax330177.Representations.TraversalMode

namespace Lax330177.Representations.ValidDirection
end Lax330177.Representations.ValidDirection

namespace Lax330177.Representations.toLabels
end Lax330177.Representations.toLabels

namespace Lax330177.Representations.Direction.directed
end Lax330177.Representations.Direction.directed

namespace Lax330177.Representations.Direction.undirected
end Lax330177.Representations.Direction.undirected

namespace Lax330177.Representations.TraversalMode.nonstrict
end Lax330177.Representations.TraversalMode.nonstrict

namespace Lax330177.Representations.TraversalMode.strict
end Lax330177.Representations.TraversalMode.strict

namespace Lax330177.Representations

noncomputable section

attribute [local instance] Classical.propDecidable

/-- A finite temporal graph with exactly `n` vertices. -/
structure Graph (n : ℕ) where
  lifetime : ℕ
  edge : Fin lifetime → Fin n → Fin n → Prop
  loopless : ∀ t u, ¬ edge t u u

structure EventStream (n h : ℕ) where
  events : List (Fin h × Fin n × Fin n)
  chronological : events.Pairwise (fun a b => a.1 ≤ b.1)
  unique : events.Nodup
  loopless : ∀ e ∈ events, e.2.1 ≠ e.2.2

def EventStream.snapshots {n h} (s : EventStream n h) : Graph n where
  lifetime := h
  edge t u v := (t,u,v) ∈ s.events
  loopless := by intro t u he; exact s.loopless _ he rfl

def occurrences {n} (G : Graph n) :=
  Finset.univ.filter (fun e : Fin G.lifetime × Fin n × Fin n => G.edge e.1 e.2.1 e.2.2)

def streamOf {n} (G : Graph n) : EventStream n G.lifetime := by
  let xs := (occurrences G).toList
  let cmp (a b : Fin G.lifetime × Fin n × Fin n) := decide (a.1 ≤ b.1)
  refine ⟨xs.mergeSort cmp, ?_, ?_, ?_⟩
  · have h := List.pairwise_mergeSort (le := cmp)
        (by simpa [cmp] using (fun a b c => @le_trans _ _ a.1 b.1 c.1 : ∀ a b c : Fin G.lifetime × Fin n × Fin n, _))
        (by intro a b; simpa [cmp] using le_total a.1 b.1) xs
    simpa [cmp] using h
  · exact (List.mergeSort_perm xs cmp).nodup_iff.mpr (Finset.nodup_toList _)
  · rintro ⟨t,u,v⟩ he huv
    change u = v at huv
    subst v
    exact G.loopless t u (by simpa [xs, occurrences] using he)

end

end Lax330177.Representations
end

-- Lax330177.StreamEdges
section
namespace Lax330177.StreamEdges

open Lax330177.Representations

axiom stream_edges {n} (G : Graph n) (t : Fin G.lifetime) (u v : Fin n) : (streamOf G).snapshots.edge t u v ↔ G.edge t u v

end Lax330177.StreamEdges
end
