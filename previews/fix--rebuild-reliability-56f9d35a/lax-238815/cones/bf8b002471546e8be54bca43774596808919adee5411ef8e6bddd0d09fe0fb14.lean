-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Insert
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax238815.Machines
section
namespace Lax238815.Machines

/-- The four kinds of states. -/
inductive StateKind
  | existential
  | universal
  | accepting
  | rejecting

/-- The two directions in which the head moves: by `-1` and by `+1`. -/
inductive Dir
  | left
  | right

/-- An alternating Turing machine with a single tape. -/
structure ATM where
  /-- The number of states. -/
  numStates : ℕ
  /-- The number of tape letters. -/
  numLetters : ℕ
  /-- The kind of every state. -/
  kind : Fin numStates → StateKind
  /-- The initial state `q₀`. -/
  init : Fin numStates
  /-- The blank letter. -/
  blank : Fin numLetters
  /-- The transitions `(q', a', d)` applicable in a state reading a letter. -/
  δ : Fin numStates → Fin numLetters → Set (Fin numStates × Fin numLetters × Dir)

namespace ATM

variable (M : ATM)

/-- The states of the machine. -/
abbrev State : Type := Fin M.numStates

variable {M}

variable (M)

end ATM

end Lax238815.Machines
end

-- Lax238815.Syntax
section
namespace Lax238815.Syntax
end Lax238815.Syntax
end

-- Lax238815.ConfigurationTree
section
namespace Lax238815.ConfigurationTree
end Lax238815.ConfigurationTree
end

-- Lax238815.TreeFormula
section
namespace Lax238815.TreeFormula
end Lax238815.TreeFormula
end

-- Lax238815.RunFormula
section
namespace Lax238815.RunFormula

open Lax238815.Syntax Lax238815.ConfigurationTree Lax238815.TreeFormula

open Lax238815.Machines

variable {M : ATM}

/-- The states of a given kind, in the order of their numbering. -/
def statesOf (M : ATM) (k : StateKind) : List M.State :=
  (List.finRange M.numStates).filter fun q =>
    match M.kind q, k with
    | .existential, .existential => true
    | .universal, .universal => true
    | .accepting, .accepting => true
    | .rejecting, .rejecting => true
    | _, _ => false

end Lax238815.RunFormula
end
