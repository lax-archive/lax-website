-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card

-- Lax956329.PortPaths
section
namespace Lax956329.PortPaths

variable {V : Type}

abbrev Position (h : ℕ) := Fin (2 * h + 1)

def graph (J : SimpleGraph V) (h : ℕ) (port : V → V → Fin (h + 1)) :
    SimpleGraph (V × Position h) :=
  SimpleGraph.fromRel fun u v =>
    (u.1 = v.1 ∧ u.2.val + 1 = v.2.val) ∨
    (J.Adj u.1 v.1 ∧ u.2.val = 2 * (port u.1 v.1).val ∧ v.2.val = 2 * (port v.1 u.1).val)

axiom independence [Fintype V] (J : SimpleGraph V) (h : ℕ) (port : V → V → Fin (h + 1)) :
    (graph J h port).indepNum = h * Fintype.card V + J.indepNum

end Lax956329.PortPaths
end
