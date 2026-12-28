-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Connectivity.Subgraph
import Mathlib.Combinatorics.SimpleGraph.Hamiltonian

-- Lax983985.Switching
section
open SimpleGraph

open scoped Classical

noncomputable section

namespace Lax983985.Switching

variable {V I : Type} {G : SimpleGraph V}

structure Switch (G : SimpleGraph V) where
  site : Set V
  a : V
  d : V
  mid : Bool → V
  left : ∀ b, G.Walk a (mid b)
  right : ∀ b, G.Walk d (mid (!b))
  left_path : ∀ b, (left b).IsPath
  right_path : ∀ b, (right b).IsPath
  left_ne : ∀ b, a ≠ mid b
  right_ne : ∀ b, d ≠ mid (!b)
  separate : ∀ b x, x ∈ (left b).support → x ∈ (right b).support → False
  cover : ∀ b x, x ∈ site ↔ x ∈ (left b).support ∨ x ∈ (right b).support

def Switch.terminal (S : Switch G) (x : V) : Prop :=
  x = S.a ∨ x = S.d ∨ ∃ b, x = S.mid b

def Switch.state (S : Switch G) (b : Bool) :=
  (S.left b).toSubgraph.spanningCoe ⊔ (S.right b).toSubgraph.spanningCoe

def Linked (S : I → Switch G) (E : SimpleGraph V) (i j : I) : Prop :=
  ∃ x ∈ (S i).site, ∃ y ∈ (S j).site, E.Reachable x y

structure Network (G : SimpleGraph V) (I : Type) where
  sw : I → Switch G
  ext : SimpleGraph V
  ext_le : ext ≤ G
  disjoint : ∀ i j x, x ∈ (sw i).site → x ∈ (sw j).site → i = j
  edge_disjoint : ∀ i b x y, ext.Adj x y → ¬ ((sw i).state b).Adj x y
  on_site : ∀ i x, x ∈ (sw i).site →
    (ext.neighborSet x).ncard = if (sw i).terminal x then 1 else 0
  off_site : ∀ x, (∀ i, x ∉ (sw i).site) → (ext.neighborSet x).ncard = 2
  meets : ∀ x, ∃ i, ∃ y ∈ (sw i).site, ext.Reachable x y
  links : ∀ i j, Relation.ReflTransGen (Linked sw ext) i j

def Network.factor (N : Network G I) (s : I → Bool) :=
  N.ext ⊔ ⨆ i, (N.sw i).state (s i)

end Lax983985.Switching

end
end

-- Lax983985.Flip
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Flip

axiom improve :
    ∀ (V I : Type) [Finite V] (G : SimpleGraph V) (N : Switching.Network G I)
      (s : I → Bool) (i : I),
      ¬ (N.factor s).Reachable (N.sw i).a (N.sw i).d →
      ∃ t, (N.factor s).Reachable ≤ (N.factor t).Reachable ∧
        (N.factor t).Reachable (N.sw i).a (N.sw i).d

end Lax983985.Flip

end
end
