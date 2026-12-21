-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.List.Basic
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Set.Basic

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

-- Lax334601.ThreePartition
section
namespace Lax334601.ThreePartition

structure Instance where
  m : Nat
  b : Nat
  a : Nat → Nat
  positive : 0 < m
  bounds : ∀ i, i < 3*m → b < 4*a i ∧ 2*a i < b
  -- List.range lists the indices from 0 to 3m − 1. Replace each by its weight (map), then require their sum to be mb.
  total : ((List.range (3*m)).map a).sum = m*b

end Lax334601.ThreePartition
end

-- Lax808846.Ram
section
namespace Lax808846.Ram
end Lax808846.Ram
end

-- Lax808846.RamComputes
section
namespace Lax808846.RamComputes
end Lax808846.RamComputes
end

-- Lax334601.CliqueWidth17Hard
section
namespace Lax334601.CliqueWidth17Hard

open ThreePartition Lax271696.CliqueExpr Lax271696.GraphEncoding

open Lax808846.Ram Lax808846.RamComputes

def unary (A : Instance) : List ℕ :=
  (A.m :: A.b :: (List.range (3*A.m)).map A.a).flatMap
    fun n => List.replicate n 1 ++ [0]

end Lax334601.CliqueWidth17Hard
end
