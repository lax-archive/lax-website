-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum

-- Lax633021.BooleanBlocks
section
namespace Lax633021.BooleanBlocks

variable {U K : Type}

inductive Expr (U K : Type)
  | literal (k : K)
  | read (u : U) (f : Bool → K)
  | gate (f : K → K → K) (a b : Expr U K)

def eval (x : U → Bool) : Expr U K → K
  | .literal k => k
  | .read u f => f (x u)
  | .gate f a b => f (eval x a) (eval x b)

end Lax633021.BooleanBlocks
end
