-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex

-- Lax528502.GraphProblems
section
namespace Lax528502.GraphProblems.Problem
end Lax528502.GraphProblems.Problem

namespace Lax528502.GraphProblems.Problem.AtLeastAsGood
end Lax528502.GraphProblems.Problem.AtLeastAsGood

namespace Lax528502.GraphProblems.Problem.connectedDominating
end Lax528502.GraphProblems.Problem.connectedDominating

namespace Lax528502.GraphProblems.Problem.dominating
end Lax528502.GraphProblems.Problem.dominating

namespace Lax528502.GraphProblems.Problem.independentDominating
end Lax528502.GraphProblems.Problem.independentDominating

namespace Lax528502.GraphProblems.Problem.longestInducedPath
end Lax528502.GraphProblems.Problem.longestInducedPath

namespace Lax528502.GraphProblems.Problem.subsetFeedback
end Lax528502.GraphProblems.Problem.subsetFeedback

namespace Lax528502.GraphProblems.Problem.totalDominating
end Lax528502.GraphProblems.Problem.totalDominating

namespace Lax528502.GraphProblems.Problem.weightedFeedback
end Lax528502.GraphProblems.Problem.weightedFeedback

namespace Lax528502.GraphProblems.Problem.words
end Lax528502.GraphProblems.Problem.words

namespace Lax528502.GraphProblems

/-- Membership bits in vertex order. -/
def incidence {n : ℕ} (S : Finset (Fin n)) : List ℕ :=
  List.ofFn fun i => if i ∈ S then 1 else 0

end Lax528502.GraphProblems
end
