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

-- Lax977378.TagSafety
section
namespace Lax977378.TagSafety
end Lax977378.TagSafety
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests
end Lax977378.RecordTests
end

-- Lax977378.OrdinaryCalls
section
namespace Lax977378.OrdinaryCalls
end Lax977378.OrdinaryCalls
end

-- Lax977378.MarkedSets
section
namespace Lax977378.MarkedSets

open Lax977378.Logic Lax977378.RecordTests Lax977378.OrdinaryCalls Lax977378.TagSafety

noncomputable def moved {c} {W A B : Graph c} (y : Fin W.size → Fin A.size)
    (z : Fin W.size → Fin B.size) (S : Finset (Fin A.size)) : Finset (Fin B.size) := by
  classical exact (Finset.univ.filter (fun j => y j ∈ S)).image z

end Lax977378.MarkedSets
end
