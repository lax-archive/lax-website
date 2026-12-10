-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex

-- Lax528502.GraphProblems
section
namespace Lax528502.GraphProblems.Problem.words
end Lax528502.GraphProblems.Problem.words

namespace Lax528502.GraphProblems

/-- The optimization problems and their additional instance data. Weights are
nonnegative integers in binary. A subset feedback vertex set hits every cycle
that visits a marked vertex. -/
inductive Problem (n : ℕ)
  | dominating | totalDominating | independentDominating | connectedDominating
  | weightedFeedback (weight : Fin n → ℕ)
  | subsetFeedback (marked : Finset (Fin n))
  | longestInducedPath

/-- Compare two feasible vertex sets according to the selected objective. -/
def Problem.AtLeastAsGood {n : ℕ} (S T : Finset (Fin n)) : Problem n → Prop
  | .weightedFeedback w => S.sum w ≤ T.sum w
  | .longestInducedPath => T.card ≤ S.card
  | _ => S.card ≤ T.card

end Lax528502.GraphProblems
end
