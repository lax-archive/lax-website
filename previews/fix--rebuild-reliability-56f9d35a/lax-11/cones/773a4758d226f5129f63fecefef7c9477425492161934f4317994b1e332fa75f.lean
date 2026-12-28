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

/-- The number of nodes declared by an expression block: its first
entry. -/
def nodeCount (t : List ℕ) : ℕ := t.getD 0 0

/-- The vertex name created at node `i`, meaningful when the operation
there creates a vertex: the names follow the operations. -/
def vertexName (t : List ℕ) (i : ℕ) : ℕ := t.getD (1 + 2 * nodeCount t + i) 0

end Lax11.InstanceEncoding
end
