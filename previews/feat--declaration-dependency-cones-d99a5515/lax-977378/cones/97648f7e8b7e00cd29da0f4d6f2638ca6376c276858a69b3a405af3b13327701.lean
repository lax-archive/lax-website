-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic.Formula
end Lax977378.Logic.Formula

namespace Lax977378.Logic.Legal
end Lax977378.Logic.Legal

namespace Lax977378.Logic.Plain
end Lax977378.Logic.Plain

namespace Lax977378.Logic.rank
end Lax977378.Logic.rank

namespace Lax977378.Logic.Formula.disj
end Lax977378.Logic.Formula.disj

namespace Lax977378.Logic.Formula.edge
end Lax977378.Logic.Formula.edge

namespace Lax977378.Logic.Formula.eq
end Lax977378.Logic.Formula.eq

namespace Lax977378.Logic.Formula.ex
end Lax977378.Logic.Formula.ex

namespace Lax977378.Logic.Formula.lt
end Lax977378.Logic.Formula.lt

namespace Lax977378.Logic.Formula.neg
end Lax977378.Logic.Formula.neg

namespace Lax977378.Logic.Formula.pred
end Lax977378.Logic.Formula.pred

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

namespace Lax977378.OuterContexts.same
end Lax977378.OuterContexts.same

namespace Lax977378.OuterContexts.within
end Lax977378.OuterContexts.within
end

-- Lax977378.TagSafety
section
namespace Lax977378.TagSafety
end Lax977378.TagSafety

namespace Lax977378.TagSafety.radius
end Lax977378.TagSafety.radius
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests
end Lax977378.RecordTests

namespace Lax977378.RecordTests.Pointed
end Lax977378.RecordTests.Pointed

namespace Lax977378.RecordTests.TestData
end Lax977378.RecordTests.TestData
end

-- Lax977378.Window
section
namespace Lax977378.Window
end Lax977378.Window
end

-- Lax977378.WindowMap
section
namespace Lax977378.WindowMap
end Lax977378.WindowMap
end

-- Lax977378.LocalCalls
section
namespace Lax977378.LocalCalls
end Lax977378.LocalCalls

namespace Lax977378.LocalCalls.Calls
end Lax977378.LocalCalls.Calls
end

-- Lax977378.CallAgreement
section
namespace Lax977378.CallAgreement
end Lax977378.CallAgreement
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
