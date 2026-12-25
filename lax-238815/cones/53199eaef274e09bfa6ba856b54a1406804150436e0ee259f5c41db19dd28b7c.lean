-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax238815.Syntax
section
namespace Lax238815.Syntax
end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics
end Lax238815.Semantics
end

-- Lax238815.ConfigurationTree
section
namespace Lax238815.ConfigurationTree

open Lax238815.Syntax Lax238815.Semantics

/-- The predicate names: `Dᵢ`, `Cᵢ`, `L` and `↓⁺` of `σ_enc`, and the names
`aux p` of further unary predicates. -/
inductive Name (α : Type)
  | D (i : ℕ)
  | C (i : ℕ)
  | L
  | desc
  | aux (p : α)

/-- The unary predicates of `σ_enc`: `Dᵢ` and `Cᵢ` for `i < N`, and `L`. -/
def IsEncUnary {α : Type} (N : ℕ) : Name α → Prop
  | .D i => i < N
  | .C i => i < N
  | .L => True
  | .desc => False
  | .aux _ => False

/-- The signature `σ_enc`: its unary predicates and the binary `↓⁺`. -/
def sigEnc {α : Type} (N : ℕ) : Set (Name α × ℕ) :=
  {s | (IsEncUnary N s.1 ∧ s.2 = 1) ∨ s = (.desc, 2)}

namespace Cell

variable {N : ℕ}

end Cell

end Lax238815.ConfigurationTree
end
