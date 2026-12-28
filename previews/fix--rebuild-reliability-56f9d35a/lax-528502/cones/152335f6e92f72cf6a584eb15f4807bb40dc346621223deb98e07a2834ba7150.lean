-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

end Lax434930.PolynomialTime
end

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax759944.BinaryWordEncoding
section
namespace Lax759944.BinaryWordEncoding
end Lax759944.BinaryWordEncoding
end

-- Lax528502.ColoringInstances
section
namespace Lax528502.ColoringInstances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax759944.BinaryWordEncoding

/-- A polynomial many-one reduction whose output satisfies the promise on every input. -/
def PolynomialManyOneReduction (source target : Language) (withOutputsIn : Language) : Prop :=
  ∃ f : Word → Word, Nonempty (Turing.TM2ComputableInPolyTime id id f) ∧
    ∀ x, f x ∈ withOutputsIn ∧ (x ∈ source ↔ f x ∈ target)

end Lax528502.ColoringInstances
end
