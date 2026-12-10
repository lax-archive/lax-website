-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic
import Mathlib.Order.Monotone.Basic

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

-- Lax977378.ContextLabels
section
namespace Lax977378.ContextLabels
end Lax977378.ContextLabels
end

-- Lax977378.Blocks
section
namespace Lax977378
end Lax977378

namespace Lax977378.Blocks
end Lax977378.Blocks

namespace Lax977378.Blocks.Partition
end Lax977378.Blocks.Partition
end

-- Lax977378.Endpoints
section
namespace Lax977378.Endpoints
end Lax977378.Endpoints
end

-- Lax977378.Refinement
section
namespace Lax977378.Refinement
end Lax977378.Refinement
end

-- Lax977378.Stage
section
namespace Lax977378.Stage
end Lax977378.Stage
end

-- Lax977378.TagSafety
section
namespace Lax977378.TagSafety
end Lax977378.TagSafety

namespace Lax977378.TagSafety.radius
end Lax977378.TagSafety.radius
end

-- Lax977378.SourceRun
section
namespace Lax977378.SourceRun.History
end Lax977378.SourceRun.History

namespace Lax977378.SourceRun.limit
end Lax977378.SourceRun.limit

namespace Lax977378.SourceRun

open Lax977378.Logic Lax977378.OuterContexts Lax977378.Blocks Lax977378.Stage Lax977378.TagSafety

structure Layer {c : Nat} (G : Graph c) where
  n : Nat
  row : Fin G.size → Fin n
  exceptions : Finset (Fin G.size)

end Lax977378.SourceRun
end
