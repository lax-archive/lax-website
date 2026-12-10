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
namespace Lax977378
end Lax977378

namespace Lax977378.Logic
end Lax977378.Logic

namespace Lax977378.Logic.Formula
end Lax977378.Logic.Formula

namespace Lax977378.Logic.Graph
end Lax977378.Logic.Graph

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

-- Lax977378.Transport
section
namespace Lax977378.Transport
end Lax977378.Transport
end

-- Lax977378.Representatives
section
namespace Lax977378.Representatives

axiom representatives {A B T I : Type} (X : Set A) (Y : Set B)
    (exceptional : Y ≃ X) (shapeA : A → T) (shapeB : B → T) (block : A → I)
    (onto : Function.Surjective block)
    (availableA : ∀ y, y ∉ Y → ∃ x ∉ X, shapeA x = shapeB y)
    (availableB : ∀ x, x ∉ X → ∃ y ∉ Y, shapeB y = shapeA x)
    (constant : ∀ x ∉ X, ∀ u ∉ X, shapeA x = shapeA u → block x = block u) :
    ∃ rep : B → A, (∀ y : Y, rep y = (exceptional y).val) ∧
      (∀ y ∉ Y, rep y ∉ X ∧ shapeA (rep y) = shapeB y) ∧
      (∀ x : X, ∃! y, rep y = x.val) ∧ Function.Surjective (block ∘ rep)

end Lax977378.Representatives
end
