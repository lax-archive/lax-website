-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Combinatorics.SimpleGraph.Bipartite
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

end Lax983985.Switching

end
end

-- Lax983985.ShortSwitch
section
open Finset

open scoped Classical

noncomputable section

namespace Lax983985.ShortSwitch

axiom exists_short :
    ∃ k : ℕ, 0 < k ∧ ∀ (V : Type) [Fintype V] (G : SimpleGraph V),
      Nonempty V → G.IsBipartite → k * Fintype.card V ≤ G.edgeSet.ncard →
      ∃ S : Switching.Switch G,
        (S.site.ncard : ℝ) ≤ 1000 * Real.log (4 * (Fintype.card V : ℝ)) ^ 4

end Lax983985.ShortSwitch

end
end
