-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fin.Basic
import Mathlib.GroupTheory.Perm.Basic

-- Lax528502.ColoringGadgets
section
namespace Lax528502.ColoringGadgets.EdgePattern
end Lax528502.ColoringGadgets.EdgePattern

namespace Lax528502.ColoringGadgets.Operation
end Lax528502.ColoringGadgets.Operation

namespace Lax528502.ColoringGadgets.EdgePattern.Edge
end Lax528502.ColoringGadgets.EdgePattern.Edge

namespace Lax528502.ColoringGadgets.EdgePattern.choice
end Lax528502.ColoringGadgets.EdgePattern.choice

namespace Lax528502.ColoringGadgets.EdgePattern.copy
end Lax528502.ColoringGadgets.EdgePattern.copy

namespace Lax528502.ColoringGadgets.EdgePattern.swap
end Lax528502.ColoringGadgets.EdgePattern.swap

namespace Lax528502.ColoringGadgets.Operation.Edge
end Lax528502.ColoringGadgets.Operation.Edge

namespace Lax528502.ColoringGadgets.Operation.choice
end Lax528502.ColoringGadgets.Operation.choice

namespace Lax528502.ColoringGadgets.Operation.copy
end Lax528502.ColoringGadgets.Operation.copy

namespace Lax528502.ColoringGadgets.Operation.swap
end Lax528502.ColoringGadgets.Operation.swap

namespace Lax528502.ColoringGadgets

/-- Two consecutive positions in a clique of size k, numbered from 0. -/
structure Consecutive (k : ℕ) where
  left : Fin k
  right : Fin k
  next : right.val = left.val + 1

variable {k : ℕ}

end Lax528502.ColoringGadgets
end
