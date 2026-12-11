-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Chain
import Mathlib.Data.List.OfFn
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.GroupTheory.Perm.Basic
import Mathlib.Tactic.DeriveFintype

-- Lax528502.ColoringGadgets
section
namespace Lax528502.ColoringGadgets

variable {k : ℕ}

/-- A crossing-edge pattern, on either finite clique positions or their numerical labels. -/
inductive EdgePattern (α : Type)
  | copy
  | swap (left right : α)
  | choice (left right : α)
  deriving DecidableEq, Inhabited

end Lax528502.ColoringGadgets
end

-- Lax528502.CliqueConstruction
section
namespace Lax528502.CliqueConstruction

open ColoringGadgets

abbrev Step := EdgePattern ℕ

/-- Check the congruence of every special step and of the total column count. -/
def Aligned (m previous : ℕ) : List Step → Prop
  | [] => previous % m = 0
  | .copy :: xs => Aligned m (previous + 1) xs
  | .swap p _ :: xs | .choice p _ :: xs =>
    (previous + 1) % m = (p + 2) % m ∧ Aligned m (previous + 1) xs

end Lax528502.CliqueConstruction
end
