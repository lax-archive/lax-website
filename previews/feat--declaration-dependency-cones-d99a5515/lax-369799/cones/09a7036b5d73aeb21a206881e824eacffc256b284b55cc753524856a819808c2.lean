-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

structure Presentation (A : RankedSet) (n : ℕ) (V : Type) where
  label : V → Symbol A
  initial : Set V
  root : Set V
  edge : V → ℕ → V ⊕ Fin n → Prop
  direction_valid : ∀ v d t, edge v d t → d < (label v).1

def Presentation.Step {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v w : V) : Prop :=
  ∃ d, S.edge v d (.inl w)

def Presentation.Reachable {A : RankedSet} {n : ℕ} {V : Type}
    (S : Presentation A n V) (v : V) : Prop :=
  ∃ r, (r ∈ S.initial ∨ r ∈ S.root) ∧ Relation.ReflTransGen S.Step r v

structure SetSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)
  reachable : ∀ v, graph.Reachable v

abbrev SetSystem.Vertex {A : RankedSet} {n : ℕ} (S : SetSystem A n) := Fin S.size

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms

open RankedSystems

structure Morphism {A : RankedSet} {n : ℕ} (S T : SetSystem A n) where
  toFun : S.Vertex → T.Vertex
  initial : ∀ v, v ∈ S.graph.initial → toFun v ∈ T.graph.initial
  root : ∀ v, v ∈ S.graph.root → toFun v ∈ T.graph.root
  label : ∀ v, T.graph.label (toFun v) = S.graph.label v
  edge : ∀ v d t, S.graph.edge v d t → T.graph.edge (toFun v) d (Sum.map toFun id t)

def Morphism.LocallySurjective {A : RankedSet} {n : ℕ} {S T : SetSystem A n}
    (f : Morphism S T) : Prop :=
  (∀ w ∈ T.graph.initial, ∃ v ∈ S.graph.initial, f.toFun v = w) ∧
  (∀ w ∈ T.graph.root, ∃ v ∈ S.graph.root, f.toFun v = w) ∧
  ∀ v d t, T.graph.edge (f.toFun v) d t →
    ∃ s, S.graph.edge v d s ∧ Sum.map f.toFun id s = t

/-- `UnfoldsTo S T` means that T is an unfolding of S. -/
def UnfoldsTo {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : Prop :=
  ∃ f : Morphism T S, f.LocallySurjective

def UnfoldEquivalent {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : Prop :=
  ∃ U : SetSystem A n, UnfoldsTo S U ∧ UnfoldsTo T U

end Lax369799.Morphisms
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism

namespace Lax369799.Algebras

open RankedSystems Morphisms Flattening

abbrev Language (A : RankedSet) := Set (System A 0)

end Lax369799.Algebras
end

-- Lax369799.UnfoldAutomata
section
namespace Lax369799.UnfoldAutomata.Labelling
end Lax369799.UnfoldAutomata.Labelling

namespace Lax369799.UnfoldAutomata

open RankedSystems Morphisms Algebras

structure WordCondition (unary nullary : ℕ) where
  states : ℕ
  initial : Fin states
  step : Fin states → (Fin unary ⊕ Fin nullary) → Fin states
  priority : Fin states → ℕ
  final : Set (Fin states)

def WordCondition.run {u z : ℕ} (D : WordCondition u z) (w : ℕ → Fin u) : ℕ → Fin D.states
  | 0 => D.initial
  | n + 1 => D.step (D.run w n) (.inl (w n))

def WordCondition.AcceptsInfinite {u z : ℕ} (D : WordCondition u z)
    (w : ℕ → Fin u) : Prop :=
  ∃ c, Even c ∧ (∀ N, ∃ n, N ≤ n ∧ D.priority (D.run w n) = c) ∧
    ∀ b, b < c → ∃ N, ∀ n, N ≤ n → D.priority (D.run w n) ≠ b

def WordCondition.AcceptsFinite {u z : ℕ} (D : WordCondition u z)
    (w : List (Fin u)) (a : Fin z) : Prop :=
  D.step (w.foldl (fun q b => D.step q (.inl b)) D.initial) (.inr a) ∈ D.final

structure UnfoldAutomaton (A : RankedSet) where
  unary : ℕ
  nullary : ℕ
  transition : ∀ n, A (n + 1) → Set (Fin (n + 1) → Fin unary)
  leafTransition : A 0 → Set (Fin nullary)
  condition : WordCondition unary nullary

abbrev Rank {A : RankedSet} {n : ℕ} (S : System A n) (v : S.val.Vertex) :=
  (S.val.graph.label v).1

structure Run {A : RankedSet} (M : UnfoldAutomaton A) (S : System A 0) where
  edgeType : ∀ v, Fin (Rank S v) → Fin M.unary
  leafType : ∀ v, Rank S v = 0 → Fin M.nullary
  transitions : ∀ v k (h : Rank S v = k + 1),
    (fun i => edgeType v (Fin.cast h.symm i)) ∈
      M.transition k (h ▸ (S.val.graph.label v).2)
  leaves : ∀ v (h : Rank S v = 0),
    leafType v h ∈ M.leafTransition (h ▸ (S.val.graph.label v).2)

structure FiniteBranch {A : RankedSet} (S : System A 0) (length : ℕ) where
  vertex : Fin (length + 1) → S.val.Vertex
  direction : ∀ i : Fin length, Fin (Rank S (vertex i.castSucc))
  starts : vertex 0 ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i.castSucc) (direction i).val (.inl (vertex i.succ))
  ends : Rank S (vertex (Fin.last length)) = 0

structure InfiniteBranch {A : RankedSet} (S : System A 0) where
  vertex : ℕ → S.val.Vertex
  direction : ∀ i, Fin (Rank S (vertex i))
  starts : vertex 0 ∈ S.val.graph.initial
  follows : ∀ i, S.val.graph.edge (vertex i) (direction i).val (.inl (vertex (i + 1)))

def Run.Accepting {A : RankedSet} {M : UnfoldAutomaton A} {S : System A 0}
    (r : Run M S) : Prop :=
  (∀ k (b : FiniteBranch S k), M.condition.AcceptsFinite
    (List.ofFn (fun i => r.edgeType (b.vertex i.castSucc) (b.direction i)))
    (r.leafType (b.vertex (Fin.last k)) b.ends)) ∧
  (∀ b : InfiniteBranch S, M.condition.AcceptsInfinite
    (fun i => r.edgeType (b.vertex i) (b.direction i)))

def Accepts {A : RankedSet} (M : UnfoldAutomaton A) (S : System A 0) : Prop :=
  ∃ T : System A 0, UnfoldEquivalent S.val T.val ∧ ∃ r : Run M T, r.Accepting

def Recognizes {A : RankedSet} (M : UnfoldAutomaton A) (L : Language A) : Prop :=
  ∀ S, S ∈ L ↔ Accepts M S

end Lax369799.UnfoldAutomata
end
