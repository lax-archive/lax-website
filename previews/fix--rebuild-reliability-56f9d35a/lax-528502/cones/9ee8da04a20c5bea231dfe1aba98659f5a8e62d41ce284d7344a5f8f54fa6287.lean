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

def EdgePattern.Edge {α : Type} [LT α] (op : EdgePattern α) (p q : α) : Prop :=
  match op with
  | .copy => p < q
  | .choice l r => p < q ∧ (p,q) ≠ (l,r)
  | .swap l r => (p < q ∧ (p,q) ≠ (l,r)) ∨ (p,q) = (l,l)

end Lax528502.ColoringGadgets
end

-- Lax528502.CliqueConstruction
section
namespace Lax528502.CliqueConstruction

open ColoringGadgets

abbrev Step := EdgePattern ℕ

/-- Delete the dummy vertex of column 0 and use the vertex numbering C−1. -/
def vertexCount (k : ℕ) (steps : List Step) : ℕ := k * (steps.length + 1) - 1

def graph (k : ℕ) (steps : List Step) : SimpleGraph (Fin (vertexCount k steps)) :=
  let column := fun (v : Fin (vertexCount k steps)) => (v.val + 1) / k
  let position := fun (v : Fin (vertexCount k steps)) => k - 1 - ((v.val + 1) % k)
  let forward := fun u v =>
    (column v = column u + 1 ∧ (steps[column u]?.getD .copy).Edge (position u) (position v)) ∨
    (column u = steps.length ∧ column v = 0 ∧ position u < position v)
  { Adj := fun u v => u ≠ v ∧ (column u = column v ∨ forward u v ∨ forward v u)
    symm := ⟨fun _ _ ⟨hne, h⟩ => ⟨hne.symm, h.elim (fun e => Or.inl e.symm)
      (fun e => Or.inr e.symm)⟩⟩
    loopless := ⟨fun _ h => h.1 rfl⟩ }

end Lax528502.CliqueConstruction
end
