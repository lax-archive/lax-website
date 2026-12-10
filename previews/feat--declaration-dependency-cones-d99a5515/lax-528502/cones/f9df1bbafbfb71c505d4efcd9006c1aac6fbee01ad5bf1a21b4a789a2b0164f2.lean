-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex

-- Lax528502.GraphProblems
section
namespace Lax528502.GraphProblems.Problem.AtLeastAsGood
end Lax528502.GraphProblems.Problem.AtLeastAsGood

namespace Lax528502.GraphProblems

/-- The optimization problems and their additional instance data. Weights are
nonnegative integers in binary. A subset feedback vertex set hits every cycle
that visits a marked vertex. -/
inductive Problem (n : ℕ)
  | dominating | totalDominating | independentDominating | connectedDominating
  | weightedFeedback (weight : Fin n → ℕ)
  | subsetFeedback (marked : Finset (Fin n))
  | longestInducedPath

/-- Membership bits in vertex order. -/
def incidence {n : ℕ} (S : Finset (Fin n)) : List ℕ :=
  List.ofFn fun i => if i ∈ S then 1 else 0

/-- Problem tag and data following the graph and its sequence. -/
def Problem.words {n : ℕ} : Problem n → List ℕ
  | .dominating => [0]
  | .totalDominating => [1]
  | .independentDominating => [2]
  | .connectedDominating => [3]
  | .weightedFeedback w => 4 :: List.ofFn w
  | .subsetFeedback marked => 5 :: incidence marked
  | .longestInducedPath => [6]

/-- Frame a graph instance and its accompanying problem data. -/
def input {n : ℕ} (x : List ℕ) (P : Problem n) : List ℕ := x.length :: x ++ P.words

end Lax528502.GraphProblems
end
