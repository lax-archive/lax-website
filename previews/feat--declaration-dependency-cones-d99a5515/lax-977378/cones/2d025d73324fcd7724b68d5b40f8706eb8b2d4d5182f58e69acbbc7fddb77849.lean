-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic.Graph
end Lax977378.Logic.Graph

namespace Lax977378.Logic.Legal
end Lax977378.Logic.Legal

namespace Lax977378.Logic.Plain
end Lax977378.Logic.Plain

namespace Lax977378.Logic.rank
end Lax977378.Logic.rank

namespace Lax977378.Logic

abbrev Var := List Nat × Nat

inductive Formula (c : Nat)
  | pred (p : Fin c) (x : Var)
  | edge (x y : Var)
  | eq (x y : Var)
  | lt (x y : Var)
  | neg (f : Formula c)
  | disj (f g : Formula c)
  | ex (x : Var) (f : Formula c)

def conj {c : Nat} (f g : Formula c) : Formula c :=
  .neg (.disj (.neg f) (.neg g))

end Lax977378.Logic
end
