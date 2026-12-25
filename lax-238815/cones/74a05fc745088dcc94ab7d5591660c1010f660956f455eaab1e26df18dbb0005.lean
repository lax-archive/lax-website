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

/-- A cell `w·w'` of the `N`-configuration tree: `|w| < 2^N` and `|w'| = N`. -/
structure Cell (N : ℕ) where
  /-- The word `w`: the configuration of the cell. -/
  w : List Bool
  /-- The word `w'`: the position of the cell, in binary. -/
  w' : List Bool
  /-- `|w| < 2^N`. -/
  hw : w.length < 2 ^ N
  /-- `|w'| = N`. -/
  hw' : w'.length = N

/-- The number written by a word in binary, most significant bit first. -/
def binValue (l : List Bool) : ℕ := l.foldl (fun n b => 2 * n + b.toNat) 0

/-- The `i`-th of the `N` bits of `n`, numbered from `0`, most significant
first. -/
def msbBit (N i n : ℕ) : Bool := n.testBit (N - 1 - i)

namespace Cell

variable {N : ℕ}

/-- The depth of the cell `w·w'`: the length of `w`. -/
def depth (c : Cell N) : ℕ := c.w.length

/-- The position of the cell `w·w'`: the number written `w'` in binary. -/
def position (c : Cell N) : ℕ := binValue c.w'

end Cell

/-- The `N`-configuration tree. -/
def configTree (N : ℕ) : Struct (Name Empty) Empty (Cell N) where
  rel
    | .D i, [c] => i < N ∧ msbBit N i c.depth = true
    | .C i, [c] => i < N ∧ msbBit N i c.position = true
    | .L, [c] => c.w.getLast? = some false
    | .desc, [c, c'] =>
        (c.w <+: c'.w ∧ c.w ≠ c'.w) ∨ (c.w = c'.w ∧ List.Lex (· < ·) c.w' c'.w')
    | _, _ => False
  const := fun e => nomatch e
  ord := fun _ _ _ => False

end Lax238815.ConfigurationTree
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures

open Lax238815.Syntax Lax238815.Semantics

variable {ν κ A : Type}

/-- A (non-strict) linear order on `A`. -/
structure IsLinOrd (le : A → A → Prop) : Prop where
  /-- Reflexivity. -/
  refl : ∀ a, le a a
  /-- Antisymmetry. -/
  antisymm : ∀ a b, le a b → le b a → a = b
  /-- Transitivity. -/
  trans : ∀ a b c, le a b → le b c → le a c
  /-- Totality. -/
  total : ∀ a b, le a b ∨ le b a

/-- The strict part `≺` of `⪯`. -/
def strict (le : A → A → Prop) (a b : A) : Prop := le a b ∧ ¬ le b a

end Lax238815.OrderedStructures
end

-- Lax238815.DescOrders
section
namespace Lax238815.DescOrders

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.ConfigurationTree

/-- Lemma 5.4, second part: two linear orders on the configuration tree define
`↓⁺`. -/
axiom desc_orders (N : ℕ) :
    ∃ le₁ le₂ : Cell N → Cell N → Prop, IsLinOrd le₁ ∧ IsLinOrd le₂ ∧
      ∀ a b : Cell N, (configTree N).rel .desc [a, b] ↔ (strict le₁ a b ∧ strict le₂ b a)

end Lax238815.DescOrders
end
