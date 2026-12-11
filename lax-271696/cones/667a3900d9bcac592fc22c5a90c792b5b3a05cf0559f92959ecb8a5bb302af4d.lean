-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic

-- Lax271696.CliqueExpr
section
namespace Lax271696.CliqueExpr
end Lax271696.CliqueExpr
end

-- Lax271696.GraphEncoding
section
namespace Lax271696.GraphEncoding
end Lax271696.GraphEncoding
end

-- Lax271696.InstanceEncoding
section
namespace Lax271696.InstanceEncoding

open Lax271696.GraphEncoding Lax271696.CliqueExpr

/-- The children of node `i`: the earlier nodes whose parent is `i`,
in increasing order. -/
def children (par : ℕ → ℕ) (i : ℕ) : List ℕ :=
  (List.range i).filter (fun c => par c == i)

end Lax271696.InstanceEncoding
end
