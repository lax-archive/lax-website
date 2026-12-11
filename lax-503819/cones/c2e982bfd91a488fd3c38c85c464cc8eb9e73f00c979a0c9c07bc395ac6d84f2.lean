-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Computability.Primrec.List
import Mathlib.Data.Fin.Tuple.Basic
import Mathlib.Data.List.Forall2

-- Lax503819.Automata
section
namespace Lax503819.Automata

/-- Binary column number of a subset of predicates. -/
def letterMask {p : ℕ} (a : Finset (Fin p)) : ℕ :=
  a.sum (fun i => 2 ^ i.val)

end Lax503819.Automata
end
