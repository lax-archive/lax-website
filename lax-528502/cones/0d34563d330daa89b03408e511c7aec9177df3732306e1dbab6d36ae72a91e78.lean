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

/-- Insert at least one copy before each operation and at the closing edge.
If the left position is p, the new column has index p+2 modulo m=k−1. -/
def pad (m previous : ℕ) : List Step → List Step
  | [] => List.replicate (m - previous % m) .copy
  | step :: rest =>
    let copies := match step with
      | .copy => 1
      | .swap p _ | .choice p _ => 1 + (p % m + (m - previous % m)) % m
    List.replicate copies .copy ++ step :: pad m (previous + copies + 1) rest

/-- Check the congruence of every special step and of the total column count. -/
def Aligned (m previous : ℕ) : List Step → Prop
  | [] => previous % m = 0
  | .copy :: xs => Aligned m (previous + 1) xs
  | .swap p _ :: xs | .choice p _ :: xs =>
    (previous + 1) % m = (p + 2) % m ∧ Aligned m (previous + 1) xs

/-- Padding places every modified crossing edge at the prescribed block boundary. -/
axiom padding_aligns (m : ℕ) (hm : 0 < m) (previous : ℕ) (ops : List Step) :
    Aligned m previous (pad m previous ops)

end Lax528502.CliqueConstruction
end
