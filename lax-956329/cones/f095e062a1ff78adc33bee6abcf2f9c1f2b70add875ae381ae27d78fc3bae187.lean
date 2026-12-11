-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers

def parent {D O S : Type} (v : D × (O × S)) : D × O := (v.1,v.2.1)

end Lax956329.PermutationCovers
end
