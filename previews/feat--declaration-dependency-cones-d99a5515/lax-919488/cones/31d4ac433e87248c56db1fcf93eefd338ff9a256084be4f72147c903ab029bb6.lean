-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Nat.Log
import Mathlib.Data.Set.Card
import Mathlib.Topology.Constructions.SumProd

-- Lax228581.TwinWidth
section
namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence

namespace Lax228581.TwinWidth

/-- The partition of a finite vertex type into singletons. -/
def singletonPartition (V : Type) [Fintype V] [DecidableEq V] :
    Finset (Finset V) :=
  Finset.univ.image fun v : V => ({v} : Finset V)

end Lax228581.TwinWidth
end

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

def Side.port {d : ℕ} {V : Type} (s : Side d V) := (s.cell, s.frame 0)

/-- The two sides of each gluing are indexed by false and true. -/
structure Diagram (d : ℕ) (V E : Type) where
  side : E → Bool → Side d V

def Diagram.IsPairing {d : ℕ} {V E : Type} (T : Diagram d V E) : Prop :=
  Function.Injective fun p : E × Bool => (T.side p.1 p.2).port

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

-- Lax919488.MultigraphTwinWidth
section
namespace Lax919488.MultigraphTwinWidth

open FacePairings Lax228581.TwinWidth

noncomputable section

def edgeMultiplicity {d : ℕ} {V E : Type} [Fintype E] (T : Diagram d V E) (u v : V) : ℕ := by
  classical
  exact (Finset.univ.filter fun e =>
    ∃ b, (T.side e b).cell = u ∧ (T.side e (!b)).cell = v).card

structure Entry where
  black : ℕ
  red : ℕ
  deriving DecidableEq

def combine (a b : Entry) : Entry :=
  if 0 < a.black ∧ 0 < b.black then ⟨1,0⟩
  else if a = ⟨0,0⟩ ∧ b = ⟨0,0⟩ then ⟨0,0⟩ else ⟨0,1⟩

structure ContractionSequence {d : ℕ} {V E : Type} [Fintype V] [Fintype E] [DecidableEq V]
    (T : Diagram d V E) (k : ℕ) where
  steps : ℕ
  parts : ℕ → Finset (Finset V)
  edges : ℕ → Finset V → Finset V → Entry
  symmetric : ∀ i A B, edges i A B = edges i B A
  initial : parts 0 = singletonPartition V
  initialEdges : ∀ u v, edges 0 {u} {v} = ⟨edgeMultiplicity T u v,0⟩
  final : (parts steps).card ≤ 1
  merge : ∀ i < steps, ∃ A ∈ parts i, ∃ B ∈ parts i, A ≠ B ∧
    let rest := ((parts i).erase A).erase B
    let C := A ∪ B
    parts (i+1) = insert C rest ∧ edges (i+1) C C = ⟨0,0⟩ ∧
    (∀ D ∈ rest, edges (i+1) C D = combine (edges i A D) (edges i B D)) ∧
    ∀ D ∈ rest, ∀ F ∈ rest, edges (i+1) D F = edges i D F
  width : ∀ i ≤ steps, ∀ A ∈ parts i, ∑ B ∈ parts i, (edges i A B).red ≤ k

def WidthAtMost {d : ℕ} {V E : Type} [Fintype V] [Fintype E] [DecidableEq V]
    (T : Diagram d V E) (k : ℕ) : Prop := Nonempty (ContractionSequence T k)

end

end Lax919488.MultigraphTwinWidth
end

-- Lax919488.StackedPillows
section
namespace Lax919488.StackedPillows

open FacePairings

abbrev Cell (V E : Type) (s : ℕ) := V ⊕ (E × Fin (2*s))

abbrev Joint (d : ℕ) (E : Type) (s : ℕ) := E × (Fin (s+1) ⊕ (Fin s × Fin d))

def leftHalf {s : ℕ} (j : Fin s) : Fin (2*s) := ⟨2*j.val, by omega⟩

def rightHalf {s : ℕ} (j : Fin s) : Fin (2*s) := ⟨2*j.val+1, by omega⟩

def originalSide {d s : ℕ} {V E : Type} (a : Side d V) : Side d (Cell V E s) :=
  ⟨.inl a.cell, a.frame⟩

def seam {d : ℕ} {V E : Type} (T : Diagram d V E) (s : ℕ) (e : E) (j : Fin (s+1)) :
    Bool → Side d (Cell V E s)
  | false => if h : j.val = 0 then originalSide (T.side e false)
      else ⟨.inr (e,rightHalf ⟨j.val-1,by omega⟩), 1⟩
  | true => if h : j.val < s then ⟨.inr (e,leftHalf ⟨j.val,h⟩), 1⟩
      else originalSide (T.side e true)

def refine {d : ℕ} {V E : Type} (T : Diagram d V E) (s : ℕ) :
    Diagram d (Cell V E s) (Joint d E s) where
  side
    | (e,.inl j), b => seam T s e j b
    | (e,.inr (j,i)), b =>
      ⟨.inr (e, if b then rightHalf j else leftHalf j), Equiv.swap 0 i.succ⟩

/-- The number of pillows in equation (1), truncated at zero. -/
def layers (n : ℕ) := 2 * Nat.clog 2 n - 1

/-- A zero-dimensional triangulation needs no pillows. -/
def depth (d n : ℕ) := if d = 0 then 0 else layers n

end Lax919488.StackedPillows
end

-- Lax919488.PillowSubdivision
section
namespace Lax919488.PillowSubdivision
end Lax919488.PillowSubdivision
end

-- Lax919488.RefinedDual
section
namespace Lax919488.RefinedDual
end Lax919488.RefinedDual
end

-- Lax919488.RefinementSize
section
namespace Lax919488.RefinementSize
end Lax919488.RefinementSize
end

-- Lax919488.RefinementBounds
section
namespace Lax919488.RefinementBounds

open FacePairings StackedPillows MultigraphTwinWidth

/-- Theorem 1 with the explicit refinement from equation (1). -/
axiom bounded_twin_width_refinement {d n m : ℕ} (T : Diagram d (Fin n) (Fin m))
    {M : Type} [TopologicalSpace M] (h : T.IsPairing) (realizes : Nonempty (T.Realization ≃ₜ M)) :
    let s := depth d n
    let U := refine T s
    let N := Fintype.card (Cell (Fin n) (Fin m) s)
    U.IsPairing ∧ U.Refines T ∧ Nonempty (U.Realization ≃ₜ M) ∧
      N ≤ n + (d+1)*n*layers n ∧
      (1 ≤ d → 2 ≤ n → (N : ℝ) ≤ 7 * d * n * Real.logb 2 n) ∧ WidthAtMost U 4

end Lax919488.RefinementBounds
end
