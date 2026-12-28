-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.List.FinRange

-- Lax762056.ColumnGraph
section
namespace Lax762056.ColumnGraph
end Lax762056.ColumnGraph
end

-- Lax762056.MaxCut
section
namespace Lax762056.MaxCut

open Finset

noncomputable def edges {n : ℕ} (F : SimpleGraph (Fin n)) :
    Finset (Fin n × Fin n) := by
  classical
  exact univ.filter fun e => e.1 < e.2 ∧ F.Adj e.1 e.2

end Lax762056.MaxCut
end

-- Lax762056.Reduction
section
namespace Lax762056.Reduction

open ColumnGraph MaxCut

noncomputable def offset {n : ℕ} (F : SimpleGraph (Fin n)) : ℕ :=
  2 * ∑ e ∈ edges F, (e.2.val - e.1.val)

end Lax762056.Reduction
end
