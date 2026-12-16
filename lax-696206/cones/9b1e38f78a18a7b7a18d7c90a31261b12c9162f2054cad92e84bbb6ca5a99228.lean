-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Computability.Primrec.List
import Mathlib.Order.Fin.Basic

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.StreamabilityProblem
section
namespace Lax696206.StreamabilityProblem

open Lax696206.DTDs

/-- A coded finite automaton: a transition table and a list of accepting states. -/
structure AutomatonCode where
  /-- The transition table: row `q` lists the states `q · 0, q · 1, …`. -/
  table : List (List ℕ)
  /-- The accepting states. -/
  accepting : List ℕ

/-- A coded DTD over the labels `0, …, m`, with root label `0`. -/
structure DTDCode where
  /-- A coded automaton for the content model of the root label `0`. -/
  rootRule : AutomatonCode
  /-- Coded automata for the content models of the labels `1, …, m`. -/
  rules : List AutomatonCode

/-- A coded DTD is the pair of its root rule and the list of its other rules. -/
def dtdCodeEquiv : DTDCode ≃ AutomatonCode × List AutomatonCode where
  toFun c := (c.rootRule, c.rules)
  invFun x := ⟨x.1, x.2⟩
  left_inv := fun _ => rfl
  right_inv := fun _ => rfl

end Lax696206.StreamabilityProblem
end
