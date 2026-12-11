-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax793645.ConstructionData
section
namespace Lax793645.ConstructionData.Binary
end Lax793645.ConstructionData.Binary

namespace Lax793645.ConstructionData.Frames
end Lax793645.ConstructionData.Frames

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample
end Lax793645.ConstructionData.Binary.HadwigerCounterexample
end

-- Lax793645.AffinePointMatrices
section
namespace Lax793645.AffinePointMatrices

/-- The outer square of the vector with constant coordinate 1 and ordinary
coordinates given by `z`. -/
def pointSquare {I : Type} (z : I → ZMod 2) : Matrix (Option I) (Option I) (ZMod 2) :=
  Matrix.vecMulVec (Option.elim' 1 z) (Option.elim' 1 z)

axiom mem_span_pointSquare_iff {I : Type} [Fintype I]
    (M : Matrix (Option I) (Option I) (ZMod 2)) :
    M ∈ Submodule.span (ZMod 2) (Set.range (@pointSquare I)) ↔
      (∀ i j, M i j = M j i) ∧ ∀ i, M (some i) (some i) = M (some i) none

section

open Lax793645.ConstructionData.Binary

open Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

variable {S T : Type} [Fintype S] [Fintype T]

end

end Lax793645.AffinePointMatrices
end
