-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Dist
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Tactic.DeriveFintype

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth
end Lax228581.TwinWidth
end

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax429075.Reductions
section
namespace Lax429075.Reductions
end Lax429075.Reductions
end

-- Lax528502.ContractionInput
section
namespace Lax528502.ContractionInput
end Lax528502.ContractionInput
end

-- Lax759944.BinaryWordEncoding
section
set_option backward.isDefEq.respectTransparency false

namespace Lax759944.BinaryWordEncoding

/-- The finite alphabet used to encode lists of natural numbers. -/
inductive Symbol
  | separator
  | zero
  | one
  deriving DecidableEq, Fintype, Inhabited

/-- Encode one natural number, including the separator which begins it. -/
def encodeNat (n : ℕ) : List Symbol :=
  .separator :: n.bits.map (fun b => if b then .one else .zero)

/-- The canonical binary encoding of a finite list of natural numbers. -/
def encode (x : List ℕ) : List Symbol :=
  x.flatMap encodeNat

end Lax759944.BinaryWordEncoding
end

-- Lax528502.ColoringInstances
section
namespace Lax528502.ColoringInstances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax759944.BinaryWordEncoding

/-- Write the RAM binary encoding over 2 symbols. A separator is 1, a zero
digit is 00, and a one digit is 01. These codewords form a prefix code. -/
def binary (words : List ℕ) : Word :=
  (encode words).flatMap fun s => match s with
    | .separator => [true]
    | .zero => [false, false]
    | .one => [false, true]

end Lax528502.ColoringInstances
end

-- Lax715214.BandwidthHardness
section
namespace Lax715214.BandwidthHardness

open Lax228581.TwinWidth Lax429075.Reductions

open Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

open Lax528502.ContractionInput

open Lax528502.ColoringInstances (binary)

/-- The vertex numbering is the supplied layout. Each edge spans at most
`b` positions in this order. -/
def LayoutHasBandwidthAtMost {n : ℕ} (G : SimpleGraph (Fin n)) (b : ℕ) : Prop :=
  ∀ i j : Fin n, G.Adj i j → Nat.dist i.val j.val ≤ b

end Lax715214.BandwidthHardness
end
