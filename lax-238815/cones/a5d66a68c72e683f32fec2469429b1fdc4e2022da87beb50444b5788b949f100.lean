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

/-- The distinguished binary symbols: `le i` is the symbol `⪯ᵢ` of a linear
order and `succ i` is the symbol `Sᵢ` of its successor relation. -/
inductive OrdSym
  | le (i : ℕ)
  | succ (i : ℕ)

variable {ν κ : Type}

namespace Formula

end Formula

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics

open Lax238815.Syntax

/-- A structure with domain `A`, over predicate names `ν` and constant symbols
`κ`. A predicate name applied to `n` terms is read at arity `n`, so `rel P`
takes the list of its arguments. -/
structure Struct (ν κ A : Type) where
  /-- The interpretation of the predicate names, at every arity. -/
  rel : ν → List A → Prop
  /-- The interpretation of the constant symbols. -/
  const : κ → A
  /-- The interpretation of the distinguished symbols `⪯ᵢ` and `Sᵢ`. -/
  ord : OrdSym → A → A → Prop

variable {ν κ A : Type}

namespace Struct

end Struct

end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures

open Lax238815.Syntax Lax238815.Semantics

variable {ν κ A : Type}

/-- Distinct elements are close if `Sᵢ` relates them, in one direction or the
other, for some `Sᵢ ∈ O`. -/
def Close (O : Set OrdSym) (𝔄 : Struct ν κ A) (a b : A) : Prop :=
  a ≠ b ∧ ∃ i, OrdSym.succ i ∈ O ∧ (𝔄.ord (.succ i) a b ∨ 𝔄.ord (.succ i) b a)

/-- Distinct elements are remote if they are not close. -/
def Remote (O : Set OrdSym) (𝔄 : Struct ν κ A) (a b : A) : Prop :=
  a ≠ b ∧ ¬ Close O 𝔄 a b

end Lax238815.OrderedStructures
end
