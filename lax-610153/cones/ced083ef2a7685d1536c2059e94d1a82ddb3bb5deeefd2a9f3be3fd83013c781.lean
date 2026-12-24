-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Finset.Card
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Hom.Basic
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Order.Interval.Set.OrdConnectedComponent
import Mathlib.Topology.Connected.Basic
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.ReturnComponents
section
namespace Lax610153.ReturnComponents

def component (h : ℝ ≃o ℝ) (z : ℝ) : Set ℝ :=
  {x | ∀ y ∈ Set.Icc (min z x) (max z x), h y ≠ y}

end Lax610153.ReturnComponents
end

-- Lax610153.Returns
section
namespace Lax610153.Returns

abbrev component := Lax610153.ReturnComponents.component

structure Orbit (h : ℝ ≃o ℝ) (z : ℝ) (I : ℤ → Set ℝ) : Prop where
  intervals : ∀ i, (I i).Nonempty ∧ (I i).OrdConnected
  apart : ∀ i j, i ≠ j → Disjoint (I i) (I j)
  whole : ∀ x, x ∈ component h z ↔ ∃ i, x ∈ I i
  next : ∀ i, h '' I i = I (i+1)
  ends : ∃ f : ℤ → ℝ, f 0 = z ∧ (∀ i, f (i+1) = h (f i)) ∧
    ((StrictMono f ∧ ∀ i, I i = Set.Ico (f i) (f (i+1))) ∨
     (StrictAnti f ∧ ∀ i, I i = Set.Ioc (f (i+1)) (f i)))

structure Numbering (h : ℝ ≃o ℝ) (n : ℝ → ℤ) : Prop where
  next : ∀ x, h x ≠ x → n (h x) = n x + 1
  intervals : ∀ z, h z ≠ z → ∃ u ∈ component h z, ∃ I, Orbit h u I ∧
    ∀ x ∈ component h z, ∀ i, x ∈ I i ↔ n x = i

end Lax610153.Returns
end
