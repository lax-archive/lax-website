-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.FiniteBranchWords
section
namespace Lax369799.FiniteBranchWords
end Lax369799.FiniteBranchWords
end

-- Lax369799.ChoicePreservingUnary
section
namespace Lax369799.ChoicePreservingUnary

open RankedSystems (RankedSet)

open FiniteSyntacticAlgebra FiniteBranchWords

inductive Expression (A : RankedSet) where
  | leaf : A 0 → Expression A
  | step : A 1 → Expression A → Expression A
  | choice : Expression A → Expression A → Expression A

end Lax369799.ChoicePreservingUnary
end
