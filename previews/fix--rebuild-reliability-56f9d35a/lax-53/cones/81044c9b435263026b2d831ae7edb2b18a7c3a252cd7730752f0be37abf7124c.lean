-- Lax dependency cone
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f

import Mathlib.Data.Fintype.Basic

-- Lax53.RankedTree
section
namespace Lax53.RankedTree

universe u

/-- A finite alphabet whose symbols have prescribed arities. -/
structure RankedAlphabet where
  Symbol : Type u
  [symbolsFintype : Fintype Symbol]
  [symbolsDecidableEq : DecidableEq Symbol]
  rank : Symbol → Nat

attribute [instance] RankedAlphabet.symbolsFintype

attribute [instance] RankedAlphabet.symbolsDecidableEq

/-- The set of child slots occurring in the alphabet. Its zero-based index
`i` represents the slot customarily numbered `i+1`. -/
def ChildIndex (A : RankedAlphabet.{u}) : Type :=
  {i : Nat // ∃ a : A.Symbol, i < A.rank a}

namespace ChildIndex

/-- Regard a child slot of a particular symbol as a child slot of the whole
alphabet. -/
def ofSymbolIndex {A : RankedAlphabet.{u}} (a : A.Symbol)
    (i : Fin (A.rank a)) : ChildIndex A :=
  ⟨i, ⟨a, i.isLt⟩⟩

end ChildIndex

namespace Node

end Node

end Lax53.RankedTree
end
