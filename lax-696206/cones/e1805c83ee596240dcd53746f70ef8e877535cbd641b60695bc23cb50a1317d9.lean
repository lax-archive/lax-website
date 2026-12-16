-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Group.Defs
import Mathlib.Algebra.GroupWithZero.Units.Fintype
import Mathlib.Computability.DFA
import Mathlib.Computability.Language
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Finset.Card
import Mathlib.Data.List.Chain
import Mathlib.Data.List.Infix
import Mathlib.Data.Set.Basic
import Mathlib.Data.Set.Defs
import Mathlib.Data.Set.Function
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.SetTheory.Cardinal.Finite

-- Lax696206.CompletedActions
section
namespace Lax696206.CompletedActions
end Lax696206.CompletedActions
end

-- Lax696206.HomeStates
section
namespace Lax696206.HomeStates
end Lax696206.HomeStates
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.RootLists
section
namespace Lax696206.RootLists
end Lax696206.RootLists
end

-- Lax696206.SystemDTD
section
namespace Lax696206.SystemDTD
end Lax696206.SystemDTD
end

-- Lax696206.Blocks
section
namespace Lax696206.Blocks
end Lax696206.Blocks
end

-- Lax696206.SiblingWords
section
namespace Lax696206.SiblingWords
end Lax696206.SiblingWords
end

-- Lax696206.ForestCodes
section
namespace Lax696206.ForestCodes
end Lax696206.ForestCodes
end

-- Lax696206.RunningExample
section
namespace Lax696206.RunningExample
end Lax696206.RunningExample
end

-- Lax696206.RunningBodies
section
namespace Lax696206.RunningBodies
end Lax696206.RunningBodies
end

-- Lax696206.RunningWeights
section
namespace Lax696206.RunningWeights
end Lax696206.RunningWeights
end

-- Lax696206.Separator
section
namespace Lax696206.Separator
end Lax696206.Separator
end

-- Lax696206.StateCompletions
section
namespace Lax696206.StateCompletions
end Lax696206.StateCompletions
end

-- Lax696206.WeightSeparator
section
namespace Lax696206.WeightSeparator
end Lax696206.WeightSeparator
end

-- Lax696206.SeparatorThatCounts
section
namespace Lax696206.SeparatorThatCounts

open Lax696206.RunningExample Lax696206.DTDs Lax696206.RootLists Lax696206.SystemDTD
  Lax696206.Blocks Lax696206.SiblingWords Lax696206.ForestCodes Lax696206.Separator
  Lax696206.WeightSeparator Lax696206.HomeStates Lax696206.StateCompletions
  Lax696206.CompletedActions Lax696206.RunningBodies Lax696206.RunningWeights

/-- The parity of the number of blocks read. -/
inductive Parity : Type where
  /-- An even number of blocks. -/
  | even : Parity
  /-- An odd number of blocks. -/
  | odd : Parity
  deriving DecidableEq

/-- The other parity. -/
def Parity.flip : Parity → Parity
  | Parity.even => Parity.odd
  | Parity.odd => Parity.even

end Lax696206.SeparatorThatCounts
end
