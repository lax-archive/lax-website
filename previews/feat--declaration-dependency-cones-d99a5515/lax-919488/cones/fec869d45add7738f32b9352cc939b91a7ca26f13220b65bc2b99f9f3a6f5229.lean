-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Topology.Constructions.SumProd

-- Lax919488.FacePairings
section
namespace Lax919488.FacePairings

abbrev Corner (d : ℕ) := Fin (d+1)

abbrev Simplex (d : ℕ) := stdSimplex ℝ (Corner d)

/-- A side of a gluing. Its frame sends the reference facet opposite 0
to the chosen facet of the cell. -/
structure Side (d : ℕ) (V : Type) where
  cell : V
  frame : Equiv.Perm (Corner d)

/-- The two sides of each gluing are indexed by false and true. -/
structure Diagram (d : ℕ) (V E : Type) where
  side : E → Bool → Side d V

/-- Reindex the barycentric coordinates by a vertex permutation. -/
def reindex {d : ℕ} (σ : Equiv.Perm (Corner d)) (x : Simplex d) : Simplex d :=
  ⟨fun i => x.val (σ.symm i), fun _ => x.property.1 _, (σ.symm.sum_comp _).trans x.property.2⟩

inductive Diagram.Gluing {d : ℕ} {V E : Type} (T : Diagram d V E) :
    (V × Simplex d) → (V × Simplex d) → Prop
  | face (e : E) (x : Simplex d) (onFace : x.val 0 = 0) :
      T.Gluing ((T.side e false).cell, reindex (T.side e false).frame x)
        ((T.side e true).cell, reindex (T.side e true).frame x)

/-- The quotient of the disjoint union of closed geometric simplices. -/
abbrev Diagram.Realization {d : ℕ} {V E : Type} (T : Diagram d V E) := Quot T.Gluing

instance {d : ℕ} {V E : Type} (T : Diagram d V E) : TopologicalSpace T.Realization :=
  letI : TopologicalSpace V := ⊥
  inferInstanceAs (TopologicalSpace (Quot T.Gluing))

def Diagram.chart {d : ℕ} {V E : Type} (T : Diagram d V E) (v : V) (x : Simplex d) :
    T.Realization := Quot.mk _ (v,x)

/-- A homeomorphism of realizations under which every new characteristic
map embeds into a model simplex of the original triangulation. -/
def Diagram.Refines {d : ℕ} {V E W F : Type} (U : Diagram d W F) (T : Diagram d V E) : Prop :=
  ∃ h : U.Realization ≃ₜ T.Realization, ∀ w, ∃ v, ∃ f : C(Simplex d, Simplex d),
    Topology.IsClosedEmbedding f ∧ ∀ x, h (U.chart w x) = T.chart v (f x)

end Lax919488.FacePairings
end
