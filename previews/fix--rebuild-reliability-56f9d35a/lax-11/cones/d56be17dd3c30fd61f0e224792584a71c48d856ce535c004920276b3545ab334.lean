-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax11.CliqueExpr
section
namespace Lax11.CliqueExpr
end Lax11.CliqueExpr
end

-- Lax11.GraphEncoding
section
namespace Lax11.GraphEncoding
end Lax11.GraphEncoding
end

-- Lax11.InstanceEncoding
section
namespace Lax11.InstanceEncoding

open Lax11.GraphEncoding Lax11.CliqueExpr

/-- The parent of node `i`: the parents follow the header entry. -/
def parent (t : List ℕ) (i : ℕ) : ℕ := t.getD (1 + i) 0

end Lax11.InstanceEncoding
end
