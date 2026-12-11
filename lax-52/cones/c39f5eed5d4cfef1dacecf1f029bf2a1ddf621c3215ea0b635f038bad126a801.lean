-- Lax dependency cone
-- Lean: v4.30.0
-- Mathlib: c5ea00351c28e24afc9f0f84379aa41082b1188f

import Mathlib.Computability.NFA
import Mathlib.ModelTheory.Semantics

-- Lax52.MSOSyntax
section
namespace Lax52.MSOSyntax
end Lax52.MSOSyntax
end

-- Lax52.MSOSemantics
section
namespace Lax52.MSOSemantics
end Lax52.MSOSemantics
end

-- Lax52.WordStructure
section
namespace Lax52.WordStructure

open FirstOrder

open FirstOrder.Language

open Lax52.MSOSyntax

open Lax52.MSOSemantics

universe u

/-- Relation symbols of the language of words over `Sigma`. -/
inductive WordRelation (Sigma : Type u) : Nat → Type u
  | letter (a : Sigma) : WordRelation Sigma 1
  | le : WordRelation Sigma 2

end Lax52.WordStructure
end
