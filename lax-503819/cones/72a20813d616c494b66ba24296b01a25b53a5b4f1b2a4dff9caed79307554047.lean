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

structure Input where
  predicates : ℕ
  transitions : List (List ℕ)
  accepting : List ℕ

abbrev Alphabet (d : Input) := Finset (Fin d.predicates)

end Lax503819.Automata
end
