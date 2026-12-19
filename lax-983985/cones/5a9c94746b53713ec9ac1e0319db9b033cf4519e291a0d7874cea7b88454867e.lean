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

end Lax983985.Switching

end
end

-- Lax983985.Roots
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.Roots

open Switching

variable {V : Type}

def need (U Q : Set V) (x : V) : ℕ :=
  if x ∈ U then 2 else if x ∈ Q then 1 else 0

structure Cover (K : SimpleGraph V) (U Q : Set V) where
  paths : SimpleGraph V
  allowed : paths ≤ K
  degree : ∀ x, (paths.neighborSet x).ncard = need U Q x
  escapes : ∀ x ∈ U, ∃ y ∈ Q, paths.Reachable x y

structure Frame (G : SimpleGraph V) (I : Type) where
  sw : I → Switch G
  fixed : SimpleGraph V
  K : SimpleGraph V
  unused : Set V
  roots : Set V
  separate : Disjoint unused roots
  fixed_le : fixed ≤ G
  K_le : K ≤ G
  sites : ∀ i j x, x ∈ (sw i).site → x ∈ (sw j).site → i = j
  avoid : ∀ i b x y, (fixed ⊔ K).Adj x y → ¬ ((sw i).state b).Adj x y
  distinct : ∀ x y, fixed.Adj x y → ¬ K.Adj x y
  on_site : ∀ i x, x ∈ (sw i).site →
    (fixed.neighborSet x).ncard + need unused roots x = if (sw i).terminal x then 1 else 0
  off_site : ∀ x, (∀ i, x ∉ (sw i).site) →
    (fixed.neighborSet x).ncard + need unused roots x = 2
  access : ∀ x, x ∉ unused → ∃ i, ∃ y ∈ (sw i).site, fixed.Reachable x y
  exits : ∀ i j, Relation.ReflTransGen (Linked sw fixed) i j

end Lax983985.Roots

end
end

-- Lax983985.AnyPairing
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.AnyPairing

axiom complete :
    ∀ (V I : Type) [Finite V] (G : SimpleGraph V) (F : Roots.Frame G I)
      (P : Roots.Cover F.K F.unused F.roots),
      ∃ N : Switching.Network G I, N.sw = F.sw ∧ N.ext = F.fixed ⊔ P.paths

end Lax983985.AnyPairing

end
end
