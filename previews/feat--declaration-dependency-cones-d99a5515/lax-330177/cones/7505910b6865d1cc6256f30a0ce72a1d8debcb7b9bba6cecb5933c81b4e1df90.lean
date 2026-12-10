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

def occurrences {n} (G : Graph n) :=
  Finset.univ.filter (fun e : Fin G.lifetime × Fin n × Fin n => G.edge e.1 e.2.1 e.2.2)

end

end Lax330177.Representations
end
