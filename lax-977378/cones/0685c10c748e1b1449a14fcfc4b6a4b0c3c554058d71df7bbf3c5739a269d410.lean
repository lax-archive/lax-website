-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic

structure Graph (c : Nat) where
  size : Nat
  edge : Fin size → Fin size → Prop
  symm : ∀ x y, edge x y → edge y x
  loopless : ∀ x, ¬ edge x x
  pred : Fin c → Fin size → Prop

end Lax977378.Logic
end

-- Lax977378.OuterContexts
section
namespace Lax977378.OuterContexts
end Lax977378.OuterContexts
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests

open Lax977378.Logic Lax977378.OuterContexts

structure Pointed (c : Nat) where
  pattern : Graph c
  center : Fin pattern.size

structure TestData (c : Nat) where
  radius : Nat
  windowRadius : Nat
  windowGraph : Graph c
  marked : Finset (Fin windowGraph.size)
  rare : Finset (Fin windowGraph.size)
  cap : Nat
  counts : List (Pointed c × Nat)
  frequent : List (Pointed c)

end Lax977378.RecordTests
end
