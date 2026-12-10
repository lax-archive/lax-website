-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax330177.Representations
section
namespace Lax330177.Representations.Direction
end Lax330177.Representations.Direction

namespace Lax330177.Representations.Graph
end Lax330177.Representations.Graph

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

structure EventStream (n h : ℕ) where
  events : List (Fin h × Fin n × Fin n)
  chronological : events.Pairwise (fun a b => a.1 ≤ b.1)
  unique : events.Nodup
  loopless : ∀ e ∈ events, e.2.1 ≠ e.2.2

end

end Lax330177.Representations
end
