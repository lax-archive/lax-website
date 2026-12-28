-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic

-- Lax983985.ExitTree
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.ExitTree

variable {E K X : Type}

def ends (l r : E → X) (e : E) : Finset X := {l e, r e}

end Lax983985.ExitTree

end
end
