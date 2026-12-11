-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.Graph.Basic
import Mathlib.Order.Fin.Basic
import Mathlib.Order.Monotone.Basic

-- Lax630294.Gossiping
section
namespace Lax630294.Gossiping

open Graph

variable {α β : Type*}

/-- A strict temporal path from `u` to `v` with respect to the labeling `ℓ`: a path
of some length `k` whose edge labels strictly increase along the path. -/
def HasTemporalPath (G : Graph α β) (ℓ : β → ℕ) (u v : α) : Prop :=
  ∃ (k : ℕ) (x : Fin (k + 1) → α) (e : Fin k → β),
    x 0 = u ∧ x (Fin.last k) = v ∧ Function.Injective x ∧
    (∀ i : Fin k, G.IsLink (e i) (x i.castSucc) (x i.succ)) ∧
    StrictMono (fun i => ℓ (e i))

/-- The labeling `ℓ` makes `G` temporally connected: every vertex reaches every
vertex by a strict temporal path. -/
def IsTemporallyConnected (G : Graph α β) (ℓ : β → ℕ) : Prop :=
  ∀ u ∈ V(G), ∀ v ∈ V(G), HasTemporalPath G ℓ u v

/-- `G` is label-connected, i.e. a yes-instance of Gossiping: some labeling makes it temporally connected. -/
def IsLabelConnected (G : Graph α β) : Prop :=
  ∃ ℓ : β → ℕ, IsTemporallyConnected G ℓ

end Lax630294.Gossiping
end
