-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.List.Lex
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Order.Interval.Set.Disjoint

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet

/-- Total weight of a vertex set. -/
def weight {n : ℕ} (w : Fin n → ℚ) (I : Finset (Fin n)) : ℚ :=
  ∑ v ∈ I, w v

end Lax263307.WeightedIndependentSet
end

-- Lax610153.Ranking
section
namespace Lax610153.Ranking
end Lax610153.Ranking
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Family (n : ℕ) := Finset (Fin n)

variable {n : ℕ}

end Lax610153.Definitions
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram

open Lax610153.Definitions Lax263307.WeightedIndependentSet

abbrev Descriptions (n : ℕ) := Finset (Family n × ℕ)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def states : Finset (Family n) := (D.image Prod.fst).filter (· ≠ ∅)

def costs (X : Family n) : Finset ℕ := (D.filter (fun p => p.1 = X)).image Prod.snd

def cost (X : Family n) : ℕ :=
  if h : (costs D X).Nonempty then (costs D X).min' h else 0

def Compatible (X Y : Family n) : Prop :=
  Disjoint X Y ∧ ∀ i ∈ X, ∀ j ∈ Y, ¬ G.Adj i j

instance : DecidableRel (Compatible G) := by
  intro X Y
  unfold Compatible
  infer_instance

def Admissible (X : Family n) (C : Finset (Family n)) : Prop :=
  C.Nonempty ∧ (∀ Y ∈ C, Y ⊂ X) ∧ (C : Set (Family n)).Pairwise (Compatible G) ∧
  (∑ Y ∈ C, cost D Y) ≤ W

instance (X : Family n) : DecidablePred (Admissible D W G X) := by
  intro C
  unfold Admissible
  infer_instance

/-- Use the sorted indices to break ties deterministically. -/
def key (S : Family n) : ℚ ×ₗ List (Fin n) := toLex (weight w S, S.sort (· ≤ ·))

def best (F : Finset (Family n)) : Family n :=
  if h : F.Nonempty then (ofLex ((F.image (key w)).max' (h.image _))).2.toFinset else ∅

def exhaustive : Family n :=
  best w (Finset.univ.powerset.filter fun S : Family n => G.IsIndepSet S)

end Lax610153.DynamicProgram
end

-- Lax610153.Tabulation
section
namespace Lax610153.Tabulation

open Finset Lax610153.Definitions Lax610153.DynamicProgram

abbrev Table (n : ℕ) := Finset (Family n × Family n)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def generate : ℕ → ℕ → Finset (Finset (Family n))
  | 0, _ => {∅}
  | k+1, B => insert ∅ (((states D).filter (fun Y => cost D Y ≤ B)).biUnion fun Y =>
      (generate k (B - cost D Y)).image (fun C => insert Y C))

def lookup (T : Table n) (Y : Family n) : Family n :=
  (T.filter (fun p => p.1 = Y)).biUnion Prod.snd

def entry (T : Table n) (X : Family n) : Family n :=
  let children := (generate D (states D).card W).filter (Admissible D W G X)
  best w (X.image (fun i => {i}) ∪ children.image (fun C => C.biUnion (lookup T)))

def table : ℕ → Table n
  | 0 => ∅
  | k+1 =>
    let T := table k
    T ∪ ((states D).filter (fun X => X.card = k+1)).image
      (fun X => (X, entry D W G w T X))

/-- The executable entry point given finite descriptions. -/
def run : Family n :=
  if n < W then exhaustive G w else entry D W G w (table D W G w (n-1)) univ

end Lax610153.Tabulation
end
