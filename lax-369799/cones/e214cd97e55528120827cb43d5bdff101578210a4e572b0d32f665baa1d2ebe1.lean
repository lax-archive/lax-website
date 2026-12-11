-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

structure Presentation (A : RankedSet) (n : ℕ) (V : Type) where
  label : V → Symbol A
  initial : Set V
  root : Set V
  edge : V → ℕ → V ⊕ Fin n → Prop
  direction_valid : ∀ v d t, edge v d t → d < (label v).1

end Lax369799.RankedSystems
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations

open RankedSystems

structure FiniteSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)

end Lax369799.FinitePresentations
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra
end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms
end

-- Lax369799.PresentationCovers
section
namespace Lax369799.PresentationCovers

open RankedSystems Morphisms

structure Cover {A : RankedSet} {n : ℕ} {V W : Type}
    (S : Presentation A n V) (T : Presentation A n W) where
  toFun : V → W
  label : ∀ v, T.label (toFun v) = S.label v
  initial : ∀ v, v ∈ S.initial → toFun v ∈ T.initial
  root : ∀ v, v ∈ S.root → toFun v ∈ T.root
  edge : ∀ v d t, S.edge v d t → T.edge (toFun v) d (Sum.map toFun id t)
  initial_lift : ∀ w, w ∈ T.initial → ∃ v, v ∈ S.initial ∧ toFun v = w
  root_lift : ∀ w, w ∈ T.root → ∃ v, v ∈ S.root ∧ toFun v = w
  edge_lift : ∀ v d t, T.edge (toFun v) d t →
    ∃ s, S.edge v d s ∧ Sum.map toFun id s = t

end Lax369799.PresentationCovers
end

-- Lax369799.SetSystemAlgebras
section
namespace Lax369799.SetSystemAlgebras

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def UnfoldEquivalent {A : RankedSet} {n : ℕ} (S T : FiniteSystem A n) : Prop :=
  ∃ U : FiniteSystem A n,
    ∃ f : PresentationCovers.Cover U.graph S.graph,
    ∃ g : PresentationCovers.Cover U.graph T.graph,
      Function.Surjective f.toFun ∧ Function.Surjective g.toFun

end Lax369799.SetSystemAlgebras
end
