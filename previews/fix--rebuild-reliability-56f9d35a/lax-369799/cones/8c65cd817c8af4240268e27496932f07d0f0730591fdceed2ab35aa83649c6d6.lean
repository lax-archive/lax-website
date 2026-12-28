-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata
end Lax369799.UnfoldAutomata
end

-- Lax369799.OmegaDeterminization
section
namespace Lax369799.OmegaDeterminization
end Lax369799.OmegaDeterminization
end

-- Lax369799.QuantitativeDeterminization
section
namespace Lax369799.QuantitativeDeterminization

def safraBound (n : ℕ) : ℕ := (2^(n+1))^((n+2)^n)

def stateBound (n : ℕ) : ℕ := safraBound n * (safraBound n)^(safraBound n)

open UnfoldAutomata OmegaDeterminization

end Lax369799.QuantitativeDeterminization
end
