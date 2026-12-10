-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.ENat.Lattice
import Mathlib.Data.ZMod.Defs

-- Lax119563.ParitySystems
section
namespace Lax119563.ParitySystems.ParitySystem.known
end Lax119563.ParitySystems.ParitySystem.known

namespace Lax119563.ParitySystems

/-- A *parity system* with variables of type `V`: homogeneous equations over `𝔽₂` in two or
three distinct variables, each given by its set of variables, and initial facts. -/
structure ParitySystem (V : Type*) where
  /-- The equations; `h` stands for `∑_{X ∈ h} X = 0`. -/
  equations : Set (Finset V)
  /-- Every equation involves two or three variables. -/
  card_equation : ∀ h ∈ equations, h.card = 2 ∨ h.card = 3
  /-- The initial facts `K₀`. -/
  initial : Set (V × ZMod 2)

namespace ParitySystem

variable {V : Type*} [DecidableEq V]

end ParitySystem

end Lax119563.ParitySystems
end
