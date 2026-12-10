-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.List.Basic
import Mathlib.Algebra.Group.WithOne.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Computability.DFA
import Mathlib.Data.Finite.Defs
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Quot
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.Monotone.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

abbrev RankedMap (A B : RankedSet) := ∀ n, A n → B n

def RankwiseFinite (A : RankedSet) : Prop := ∀ n, Finite (A n)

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

/-- Restrict to reachable vertices and enumerate the resulting finite set. -/
noncomputable def trim {A : RankedSet} {n : ℕ} {V : Type} [Fintype V]
    (S : Presentation A n V) : SetSystem A n := by
  classical
  let W := {v : V // S.Reachable v}
  let e : W ≃ Fin (Fintype.card W) := Fintype.equivFin W
  let g : Fin (Fintype.card W) → V := fun v => (e.symm v).val
  let G : Presentation A n (Fin (Fintype.card W)) := {
    label := fun v => S.label (g v)
    initial := fun v => S.initial (g v)
    root := fun v => S.root (g v)
    edge := fun v d t => S.edge (g v) d (Sum.map g id t)
    direction_valid := fun v d t h => S.direction_valid (g v) d _ h }
  refine ⟨Fintype.card W, G, ?_⟩
  intro v
  obtain ⟨r, hr, hp⟩ := (e.symm v).property
  have rr : S.Reachable r := ⟨r, hr, .refl⟩
  refine ⟨e ⟨r, rr⟩, ?_, ?_⟩
  · change S.initial (g (e ⟨r, rr⟩)) ∨ S.root (g (e ⟨r, rr⟩))
    simp only [g, Equiv.symm_apply_apply]
    exact hr
  · have liftPath : ∀ {a b : V} (h : Relation.ReflTransGen S.Step a b)
        (ha : S.Reachable a) (hb : S.Reachable b),
        Relation.ReflTransGen G.Step (e ⟨a, ha⟩) (e ⟨b, hb⟩) := by
      intro a b h
      induction h with
      | refl => intro ha hb; exact .refl
      | @tail b c h hbc ih =>
        intro ha hc
        have hb : S.Reachable b := by
          obtain ⟨r, hr, hp⟩ := ha
          exact ⟨r, hr, hp.trans h⟩
        apply Relation.ReflTransGen.tail (ih ha hb)
        obtain ⟨d, hd⟩ := hbc
        exact ⟨d, by simpa [G, g] using hd⟩
    simpa using liftPath hp rr (e.symm v).property

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

def relabel {A B : RankedSet} (f : RankedMap A B) {n : ℕ}
    (S : SetSystem A n) : SetSystem B n where
  size := S.size
  graph := { S.graph with label := fun v => ⟨(S.graph.label v).1,
    f _ (S.graph.label v).2⟩ }
  reachable := S.reachable

def relabelSystem {A B : RankedSet} (f : RankedMap A B) {n : ℕ}
    (S : System A n) : System B n := ⟨relabel f S.val, S.property⟩

def atomic {A : RankedSet} {n : ℕ} (a : A n) : SetSystem A n where
  size := 1
  graph := {
    label := fun _ => ⟨n, a⟩
    initial := Set.univ
    root := ∅
    edge := fun _ d t => ∃ i : Fin n, d = i.val ∧ t = Sum.inr i
    direction_valid := by rintro _ _ _ ⟨i, rfl, rfl⟩; exact i.isLt }
  reachable := fun v => ⟨v, Or.inl (Set.mem_univ v), .refl⟩

def atomicSystem {A : RankedSet} {n : ℕ} (a : A n) : System A n :=
  ⟨atomic a, by
    change (∃ i : Fin 1, Set.univ = {i}) ∧ (∅ : Set (Fin 1)) = ∅ ∧ _
    refine ⟨⟨0, by ext v; simp [Subsingleton.elim v 0]⟩, rfl, ?_⟩
    intro v d hd
    refine ⟨Sum.inr ⟨d, hd⟩, ⟨⟨d, hd⟩, rfl, rfl⟩, ?_⟩
    rintro t ⟨i, hi, rfl⟩
    congr 1
    exact Fin.ext hi.symm⟩

noncomputable def uproot {A : RankedSet} {n : ℕ} (S : SetSystem A n) : SetSystem A n :=
  trim { S.graph with initial := S.graph.root, root := ∅ }

def plant {A : RankedSet} {n : ℕ} (S : SetSystem A n) : SetSystem A n where
  size := S.size
  graph := { S.graph with initial := ∅, root := S.graph.root ∪ S.graph.initial }
  reachable := by
    intro v
    obtain ⟨r, hr, hp⟩ := S.reachable v
    exact ⟨r, Or.inr (hr.elim Or.inr Or.inl), hp⟩

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution

namespace Lax369799.Flattening

open RankedSystems

abbrev Inner {A : RankedSet} {n : ℕ} (S : SetSystem (SetSystem A) n)
    (v : S.Vertex) := (S.graph.label v).2

noncomputable def flatten {A : RankedSet} {n : ℕ}
    (S : SetSystem (SetSystem A) n) : SetSystem A n :=
  trim (V := (v : S.Vertex) × (Inner S v).Vertex) {
    label := fun v => (Inner S v.1).graph.label v.2
    initial := fun v => v.1 ∈ S.graph.initial ∧ v.2 ∈ (Inner S v.1).graph.initial
    root := fun v => v.2 ∈ (Inner S v.1).graph.root ∨
      (v.1 ∈ S.graph.root ∧ v.2 ∈ (Inner S v.1).graph.initial)
    edge := fun v d t =>
      (∃ w, (Inner S v.1).graph.edge v.2 d (.inl w) ∧ t = .inl ⟨v.1, w⟩) ∨
      (∃ i : Fin (S.graph.label v.1).1,
        (Inner S v.1).graph.edge v.2 d (.inr i) ∧
        ((∃ w : (v : S.Vertex) × (Inner S v).Vertex,
          S.graph.edge v.1 i.val (.inl w.1) ∧
          w.2 ∈ (Inner S w.1).graph.initial ∧ t = .inl w) ∨
         (∃ j, S.graph.edge v.1 i.val (.inr j) ∧ t = .inr j)))
    direction_valid := by
      intro v d t h
      rcases h with ⟨w, hw, _⟩ | ⟨i, hi, _⟩
      · exact (Inner S v.1).graph.direction_valid v.2 d _ hw
      · exact (Inner S v.1).graph.direction_valid v.2 d _ hi }

abbrev WithHole (A : RankedSet) (k : ℕ) : RankedSet := fun n => A n ⊕ PLift (k = n)

def IsHole {A : RankedSet} {k : ℕ} (a : Symbol (WithHole A k)) : Prop :=
  ∃ h, a.2 = Sum.inr h

structure SetContext (A : RankedSet) (k n : ℕ) where
  system : SetSystem (WithHole A k) n
  one_hole : ∃! v, IsHole (system.graph.label v)

/-- The flattening relation avoids making a choice of proof of determinism. -/
def SystemFlattening {A : RankedSet} {n : ℕ}
    (S : System (System A) n) (T : System A n) : Prop :=
  T.val = flatten (relabel (fun _ U => U.val) S.val)

end Lax369799.Flattening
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

def Isomorphic {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : Prop :=
  ∃ f : Morphism S T, Function.Bijective f.toFun ∧ f.LocallySurjective

/-- `UnfoldsTo S T` means that T is an unfolding of S. -/
def UnfoldsTo {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : Prop :=
  ∃ f : Morphism T S, f.LocallySurjective

def UnfoldEquivalent {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : Prop :=
  ∃ U : SetSystem A n, UnfoldsTo S U ∧ UnfoldsTo T U

def DirectResolution {A : RankedSet} {n : ℕ} (S : SetSystem A n)
    (T : System A n) : Prop := Nonempty (Morphism T.val S)

def InitYield {A : RankedSet} {n : ℕ} (S : SetSystem A n)
    (T : System A n) : Prop :=
  ∃ D : System A n, DirectResolution S D ∧ UnfoldsTo T.val D.val

def Yield {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : Prop :=
  (∃ U : System A n, InitYield S U ∧ T = U.val) ∨
  (∃ U : System A n, InitYield (uproot S) U ∧ T = plant U.val)

end Lax369799.Morphisms
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism

namespace Lax369799.Algebras

open RankedSystems Morphisms Flattening

structure Algebra (A : RankedSet) where
  eval : ∀ n, System A n → A n
  isomorphic : ∀ n (S T : System A n), Isomorphic S.val T.val → eval n S = eval n T
  unit : ∀ n (a : A n), eval n (atomicSystem a) = a
  associative : ∀ n (S : System (System A) n) (T : System A n),
    SystemFlattening S T → eval n (relabelSystem eval S) = eval n T

abbrev Language (A : RankedSet) := Set (System A 0)

def UnfoldInvariantLanguage {A : RankedSet} (L : Language A) : Prop :=
  ∀ S T, UnfoldEquivalent S.val T.val → (S ∈ L ↔ T ∈ L)

def Recognizes {A B : RankedSet} (E : Algebra B) (η : RankedMap A B)
    (F : Set (B 0)) (L : Language A) : Prop :=
  ∀ T, T ∈ L ↔ E.eval 0 (relabelSystem η T) ∈ F

def Recognizable {A : RankedSet} (L : Language A) : Prop :=
  ∃ (B : RankedSet) (E : Algebra B) (η : RankedMap A B) (F : Set (B 0)),
    RankwiseFinite B ∧ Recognizes E η F L

end Lax369799.Algebras
end

-- Lax369799.UnfoldAutomata
section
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

/-- An assignment of branch types, before imposing transition constraints. -/
structure Labelling {A : RankedSet} (u z : ℕ) (S : System A 0) where
  edgeType : ∀ v, Fin (Rank S v) → Fin u
  leafType : ∀ v, Rank S v = 0 → Fin z

structure Run {A : RankedSet} (M : UnfoldAutomaton A) (S : System A 0) where
  edgeType : ∀ v, Fin (Rank S v) → Fin M.unary
  leafType : ∀ v, Rank S v = 0 → Fin M.nullary
  transitions : ∀ v k (h : Rank S v = k + 1),
    (fun i => edgeType v (Fin.cast h.symm i)) ∈
      M.transition k (h ▸ (S.val.graph.label v).2)
  leaves : ∀ v (h : Rank S v = 0),
    leafType v h ∈ M.leafTransition (h ▸ (S.val.graph.label v).2)

abbrev Run.toLabelling {A : RankedSet} {M : UnfoldAutomaton A} {S : System A 0}
    (r : Run M S) : Labelling M.unary M.nullary S := ⟨r.edgeType, r.leafType⟩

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

end Lax369799.UnfoldAutomata
end

-- Lax369799.OmegaDeterminization
section
namespace Lax369799.OmegaDeterminization
end Lax369799.OmegaDeterminization

namespace Lax369799.OmegaDeterminization.Buchi
end Lax369799.OmegaDeterminization.Buchi
end

-- Lax369799.InfiniteRamsey
section
namespace Lax369799
end Lax369799

namespace Lax369799.InfiniteRamsey
end Lax369799.InfiniteRamsey
end

-- Lax369799.WordFactorization
section
namespace Lax369799.WordFactorization
end Lax369799.WordFactorization
end

-- Lax369799.OmegaProducts
section
namespace Lax369799.OmegaProducts
end Lax369799.OmegaProducts
end

-- Lax369799.SemigroupFactorization
section
namespace Lax369799.SemigroupFactorization
end Lax369799.SemigroupFactorization
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations.sumPresentation
end Lax369799.FinitePresentations.sumPresentation

namespace Lax369799.FinitePresentations

open RankedSystems

structure FiniteSystem (A : RankedSet) (n : ℕ) where
  size : ℕ
  graph : Presentation A n (Fin size)

abbrev FiniteSystem.Vertex {A : RankedSet} {n : ℕ} (S : FiniteSystem A n) := Fin S.size

def ofSetSystem {A : RankedSet} {n : ℕ} (S : SetSystem A n) : FiniteSystem A n :=
  ⟨S.size, S.graph⟩

def atomic {A : RankedSet} {n : ℕ} (a : A n) : FiniteSystem A n :=
  ofSetSystem (RankedSystems.atomic a)

def reindex {A : RankedSet} {n : ℕ} {V W : Type}
    (G : Presentation A n V) (e : V ≃ W) : Presentation A n W where
  label := fun w => G.label (e.symm w)
  initial := fun w => G.initial (e.symm w)
  root := fun w => G.root (e.symm w)
  edge := fun w d t => G.edge (e.symm w) d (Sum.map e.symm id t)
  direction_valid := fun _ d _ h => G.direction_valid _ d _ h

noncomputable def enumerate {A : RankedSet} {n : ℕ} {V : Type} [Fintype V]
    (G : Presentation A n V) : FiniteSystem A n :=
  ⟨Fintype.card V, reindex G (Fintype.equivFin V)⟩

/-- Turn all initial vertices into roots without deleting vertices. -/
def plant {A : RankedSet} {n : ℕ} (S : FiniteSystem A n) : FiniteSystem A n where
  size := S.size
  graph := { S.graph with initial := ∅, root := S.graph.root ∪ S.graph.initial }

abbrev Inner {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) (v : V) := (P.label v).2

/-- A vertex of a flattened presentation retains its outer and inner positions. -/
abbrev FlattenedVertex {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) := (v : V) × (Inner P v).Vertex

def flattenPresentation {A : RankedSet} {n : ℕ} {V : Type}
    (P : Presentation (FiniteSystem A) n V) :
    Presentation A n (FlattenedVertex P) where
  label := fun v => (Inner P v.1).graph.label v.2
  initial := fun v => P.initial v.1 ∧ (Inner P v.1).graph.initial v.2
  root := fun v => (Inner P v.1).graph.root v.2 ∨
    (P.root v.1 ∧ (Inner P v.1).graph.initial v.2)
  edge := fun v d t =>
    (∃ w, (Inner P v.1).graph.edge v.2 d (.inl w) ∧ t = .inl ⟨v.1, w⟩) ∨
    (∃ i : Fin (P.label v.1).1, (Inner P v.1).graph.edge v.2 d (.inr i) ∧
      ((∃ w : (v : V) × (Inner P v).Vertex,
        P.edge v.1 i.val (.inl w.1) ∧ (Inner P w.1).graph.initial w.2 ∧ t = .inl w) ∨
       (∃ j, P.edge v.1 i.val (.inr j) ∧ t = .inr j)))
  direction_valid := by
    intro v d t h
    rcases h with ⟨w, hw, _⟩ | ⟨i, hi, _⟩
    · exact (Inner P v.1).graph.direction_valid _ d _ hw
    · exact (Inner P v.1).graph.direction_valid _ d _ hi

noncomputable def flatten {A : RankedSet} {n : ℕ}
    (S : FiniteSystem (FiniteSystem A) n) : FiniteSystem A n :=
  enumerate (flattenPresentation S.graph)

def relabel {A B : RankedSet} (f : RankedMap A B) {n : ℕ}
    (S : FiniteSystem A n) : FiniteSystem B n where
  size := S.size
  graph := {
    label := fun v => ⟨(S.graph.label v).1, f _ (S.graph.label v).2⟩
    initial := S.graph.initial
    root := S.graph.root
    edge := S.graph.edge
    direction_valid := S.graph.direction_valid }

def withLabels {A B : RankedSet} {n : ℕ} (P : FiniteSystem B n)
    (q : ∀ v : P.Vertex, A (P.graph.label v).1) : FiniteSystem A n where
  size := P.size
  graph := {
    label := fun v => ⟨(P.graph.label v).1, q v⟩
    initial := P.graph.initial
    root := P.graph.root
    edge := P.graph.edge
    direction_valid := P.graph.direction_valid }

structure PresentationIso {A : RankedSet} {n : ℕ} {V W : Type}
    (G : Presentation A n V) (H : Presentation A n W) where
  vertex : V ≃ W
  label : ∀ v, H.label (vertex v) = G.label v
  initial : ∀ v, H.initial (vertex v) ↔ G.initial v
  root : ∀ v, H.root (vertex v) ↔ G.root v
  edge : ∀ v d t, H.edge (vertex v) d (Sum.map vertex id t) ↔ G.edge v d t

def Isomorphic {A : RankedSet} {n : ℕ} (S T : FiniteSystem A n) : Prop :=
  Nonempty (PresentationIso S.graph T.graph)

end Lax369799.FinitePresentations
end

-- Lax369799.FiniteContexts
section
namespace Lax369799.FiniteContexts

open RankedSystems FinitePresentations

open Flattening (WithHole IsHole)

structure Context (A : RankedSet) (k n : ℕ) where
  system : FiniteSystem (WithHole A k) n
  one_hole : ∃! v, IsHole (system.graph.label v)

def substitution {A : RankedSet} {k : ℕ} (S : FiniteSystem A k) :
    RankedMap (WithHole A k) (FiniteSystem A) :=
  fun _ a => match a with
    | .inl a => FinitePresentations.atomic a
    | .inr ⟨h⟩ => h ▸ S

noncomputable def plug {A : RankedSet} {k n : ℕ} (C : Context A k n)
    (S : FiniteSystem A k) : FiniteSystem A n :=
  flatten (FinitePresentations.relabel (substitution S) C.system)

end Lax369799.FiniteContexts
end

-- Lax369799.FiniteContextualOrder
section
namespace Lax369799.FiniteContextualOrder

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts

abbrev ClosedProperty (A : RankedSet) := Set (FiniteSystem A 0)

def Below {A : RankedSet} (F : ClosedProperty A) {n : ℕ}
    (S T : FiniteSystem A n) : Prop :=
  ∀ C : Context A n 0, plug C S ∈ F → plug C T ∈ F

def Equivalent {A : RankedSet} (F : ClosedProperty A) {n : ℕ}
    (S T : FiniteSystem A n) : Prop := Below F S T ∧ Below F T S

abbrev Carrier {A : RankedSet} (F : ClosedProperty A) : RankedSet :=
  fun n => Quot (@Equivalent A F n)

def quotientMap {A : RankedSet} (F : ClosedProperty A) :
    RankedSystems.RankedMap (FiniteSystem A) (Carrier F) := fun _ => Quot.mk _

def ClassBelow {A : RankedSet} (F : ClosedProperty A) {n : ℕ}
    (a b : Carrier F n) : Prop :=
  Quot.liftOn₂ a b (Below F)
    (fun _ _ _ h => propext ⟨fun g C hc => h.1 C (g C hc), fun g C hc => h.2 C (g C hc)⟩)
    (fun _ _ _ h => propext ⟨fun g C hc => g C (h.2 C hc), fun g C hc => g C (h.1 C hc)⟩)

end Lax369799.FiniteContextualOrder
end

-- Lax369799.FiniteSyntacticAlgebra
section
namespace Lax369799.FiniteSyntacticAlgebra

open RankedSystems (RankedSet)

open FinitePresentations FiniteContextualOrder

structure Algebra (A : RankedSet) where
  eval : ∀ n, FiniteSystem A n → A n
  unit : ∀ n (a : A n), eval n (atomic a) = a
  associative : ∀ n (S : FiniteSystem (FiniteSystem A) n),
    eval n (relabel eval S) = eval n (flatten S)
  isomorphic : ∀ n (S T : FiniteSystem A n), Isomorphic S T → eval n S = eval n T

def AcceptingClass {A : RankedSet} (F : ClosedProperty A) (a : Carrier F 0) : Prop :=
  ∃ S : FiniteSystem A 0, quotientMap F 0 S = a ∧ S ∈ F

end Lax369799.FiniteSyntacticAlgebra
end

-- Lax369799.FiniteBranchWords
section
namespace Lax369799.FiniteBranchWords.chain
end Lax369799.FiniteBranchWords.chain

namespace Lax369799.FiniteBranchWords.machine
end Lax369799.FiniteBranchWords.machine

namespace Lax369799.FiniteBranchWords

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def application {A : RankedSet} (b : A 1) (a : A 0) : FiniteSystem A 0 where
  size := 2
  graph := {
    label := Fin.cases ⟨1, b⟩ (fun _ => ⟨0, a⟩)
    initial := {0}
    root := ∅
    edge := fun v d t => v = 0 ∧ d = 0 ∧ t = .inl 1
    direction_valid := by rintro v d t ⟨rfl, rfl, _⟩; exact Nat.zero_lt_one }

def act {A : RankedSet} (E : Algebra A) (b : A 1) (a : A 0) : A 0 :=
  E.eval 0 (application b a)

def value {A : RankedSet} (E : Algebra A) (w : List (A 1)) (a : A 0) : A 0 :=
  w.foldr (act E) a

end Lax369799.FiniteBranchWords
end

-- Lax369799.UnaryComposition
section
namespace Lax369799.UnaryComposition

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra

def application {A : RankedSet} {n : ℕ} (b : A 1) (a : A n) : FiniteSystem A n where
  size := 2
  graph := {
    label := Fin.cases ⟨1, b⟩ (fun _ => ⟨n, a⟩)
    initial := {0}
    root := ∅
    edge := fun v d t =>
      (v = 0 ∧ d = 0 ∧ t = .inl 1) ∨
      (v = 1 ∧ ∃ j : Fin n, d = j.val ∧ t = .inr j)
    direction_valid := by
      rintro v d t (⟨rfl, rfl, _⟩ | ⟨rfl, j, rfl, _⟩)
      · exact Nat.zero_lt_one
      · exact j.isLt }

def act {A : RankedSet} (E : Algebra A) {n : ℕ} (b : A 1) (a : A n) : A n :=
  E.eval n (application b a)

def product {A : RankedSet} (E : Algebra A) (a b : A 1) : A 1 := act E a b

end Lax369799.UnaryComposition
end

-- Lax369799.UnaryFactorization
section
namespace Lax369799.UnaryFactorization

open RankedSystems (RankedSet)

open FinitePresentations FiniteSyntacticAlgebra UnaryComposition

def block {A : RankedSet} (E : Algebra A) (w : ℕ → A 1) (i j : ℕ) : A 1 :=
  ((List.range' (i + 1) (j - i - 1)).map w).foldl (product E) (w i)

def lasso {A : RankedSet} (a e : A 1) : FiniteSystem A 0 where
  size := 2
  graph := {
    label := Fin.cases ⟨1, a⟩ (fun _ => ⟨1, e⟩)
    initial := {0}
    root := ∅
    edge := fun _ d t => d = 0 ∧ t = .inl 1
    direction_valid := by
      rintro v d t ⟨rfl, _⟩
      exact Fin.cases Nat.zero_lt_one (fun _ => Nat.zero_lt_one) v }

end Lax369799.UnaryFactorization
end

-- Lax369799.AlgebraicOmegaWords
section
namespace Lax369799.AlgebraicOmegaWords

open RankedSystems (RankedSet)

open FiniteSyntacticAlgebra UnaryComposition UnaryFactorization UnfoldAutomata

def Accepts {A : RankedSet} (E : Algebra A) (F : Set (A 0)) (w : ℕ → A 1) : Prop :=
  ∃ (a e : A 1) (cut : ℕ → ℕ), E.eval 0 (lasso a e) ∈ F ∧
    product E e e = e ∧ product E a e = a ∧ StrictMono cut ∧ 0 < cut 0 ∧
    block E w 0 (cut 0) = a ∧ ∀ i, block E w (cut i) (cut (i + 1)) = e

end Lax369799.AlgebraicOmegaWords
end

-- Lax369799.CombinedWordCondition
section
namespace Lax369799.CombinedWordCondition
end Lax369799.CombinedWordCondition
end

-- Lax369799.AlgebraicBranchCondition
section
namespace Lax369799.AlgebraicBranchCondition
end Lax369799.AlgebraicBranchCondition
end

-- Lax369799.SetAlgebras
section
namespace Lax369799.SetAlgebras
end Lax369799.SetAlgebras

namespace Lax369799.SetAlgebras.SetAlgebra
end Lax369799.SetAlgebras.SetAlgebra

namespace Lax369799.SetAlgebras.SetAlgebraMorphism
end Lax369799.SetAlgebras.SetAlgebraMorphism
end

-- Lax369799.SyntacticOrder
section
namespace Lax369799.SyntacticOrder.SyntacticAlgebra
end Lax369799.SyntacticOrder.SyntacticAlgebra

namespace Lax369799.SyntacticOrder

open RankedSystems Morphisms Flattening Algebras SetAlgebras

def Accepting {A : RankedSet} (L : Language A) (S : SetSystem A 0) : Prop :=
  ∀ T, Yield S T → ∃ U : System A 0, U ∈ L ∧ (T = U.val ∨ T = plant U.val)

end Lax369799.SyntacticOrder
end

-- Lax369799.AutomatonProperty
section
namespace Lax369799.AutomatonProperty
end Lax369799.AutomatonProperty
end

-- Lax369799.UnarySystems
section
namespace Lax369799.UnarySystems
end Lax369799.UnarySystems
end

-- Lax369799.DeterministicElements
section
namespace Lax369799.DeterministicElements

open RankedSystems SetAlgebras AutomatonProperty

/-- The disjoint unary letters b_i, with each sole edge going to x_i. -/
def parallel {A : RankedSet} {n : ℕ} (b : Fin n → A 1) : SetSystem A n where
  size := n
  graph := {
    label := fun v => ⟨1, b v⟩
    initial := Set.univ
    root := ∅
    edge := fun v d t => d = 0 ∧ t = .inr v
    direction_valid := by rintro v d t ⟨rfl, _⟩; exact Nat.zero_lt_one }
  reachable := fun v => ⟨v, Or.inl trivial, .refl⟩

end Lax369799.DeterministicElements
end

-- Lax369799.AlgebraicTransitions
section
namespace Lax369799.AlgebraicTransitions

open RankedSystems SetAlgebras AutomatonProperty UnfoldAutomata

noncomputable def decodeTypes {B : RankedSet} [Fintype (B 1)] {n : ℕ}
    (b : Fin n → Fin (Fintype.card (B 1))) : Fin n → B 1 :=
  fun i => (Fintype.equivFin (B 1)).symm (b i)

end Lax369799.AlgebraicTransitions
end

-- Lax369799.FiniteAcceptance
section
namespace Lax369799.FiniteAcceptance

open RankedSystems (RankedSet)

open FinitePresentations FiniteContextualOrder

def Accepting {A : RankedSet} (L : Algebras.Language A) (S : FiniteSystem A 0) : Prop :=
  SyntacticOrder.Accepting L (RankedSystems.trim S.graph)

end Lax369799.FiniteAcceptance
end

-- Lax369799.PresentationCovers
section
namespace Lax369799.PresentationCovers
end Lax369799.PresentationCovers

namespace Lax369799.PresentationCovers.Cover
end Lax369799.PresentationCovers.Cover
end

-- Lax369799.FiniteMorphisms
section
namespace Lax369799.FiniteMorphisms
end Lax369799.FiniteMorphisms

namespace Lax369799.FiniteMorphisms.Morphism
end Lax369799.FiniteMorphisms.Morphism
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions
end Lax369799.Resolutions

namespace Lax369799.Resolutions.FlattenResolution
end Lax369799.Resolutions.FlattenResolution
end

-- Lax369799.SyntacticAlgebraTheorems
section
namespace Lax369799.SyntacticAlgebraTheorems
end Lax369799.SyntacticAlgebraTheorems
end

-- Lax369799.FiniteProfiles
section
namespace Lax369799.FiniteProfiles
end Lax369799.FiniteProfiles
end

-- Lax369799.BoundedProfileRefinement
section
namespace Lax369799.BoundedProfileRefinement
end Lax369799.BoundedProfileRefinement
end

-- Lax369799.ResolutionFamilies
section
namespace Lax369799.ResolutionFamilies
end Lax369799.ResolutionFamilies

namespace Lax369799.ResolutionFamilies.Witness
end Lax369799.ResolutionFamilies.Witness
end

-- Lax369799.FiniteResolutionNormalForms
section
namespace Lax369799.FiniteResolutionNormalForms
end Lax369799.FiniteResolutionNormalForms

namespace Lax369799.FiniteResolutionNormalForms.Component
end Lax369799.FiniteResolutionNormalForms.Component
end

-- Lax369799.FlatteningTheorems
section
namespace Lax369799.FlatteningTheorems
end Lax369799.FlatteningTheorems
end

-- Lax369799.Renaming
section
namespace Lax369799.Renaming
end Lax369799.Renaming
end

-- Lax369799.SystemEvaluation
section
namespace Lax369799.SystemEvaluation
end Lax369799.SystemEvaluation

namespace Lax369799.SystemEvaluation.fillLetter
end Lax369799.SystemEvaluation.fillLetter
end

-- Lax369799.ContextRelabelling
section
namespace Lax369799.ContextRelabelling
end Lax369799.ContextRelabelling
end

-- Lax369799.ContextDecomposition
section
namespace Lax369799.ContextDecomposition
end Lax369799.ContextDecomposition

namespace Lax369799.ContextDecomposition.Boundary
end Lax369799.ContextDecomposition.Boundary

namespace Lax369799.ContextDecomposition.piece
end Lax369799.ContextDecomposition.piece

namespace Lax369799.ContextDecomposition.recomposePresentation
end Lax369799.ContextDecomposition.recomposePresentation
end

-- Lax369799.ExtremalContexts
section
namespace Lax369799.ExtremalContexts

open RankedSystems Flattening SetAlgebras AutomatonProperty

structure Boundary (k : ℕ) where
  root : Prop
  loops : Set (Fin k)

/-- The root piece has index zero; direction i uses piece i+1. -/
def normalPresentation {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) : Presentation (WithHole A k) 0 (Fin (k + 2)) where
  label := Fin.cases ⟨k, Sum.inr ⟨rfl⟩⟩ (fun i => ⟨1, Sum.inl (m i)⟩)
  initial := ∅
  root := fun v => v = (0 : Fin (k + 1)).succ ∨ (v = 0 ∧ B.root)
  edge := fun v d t => Fin.cases
    ((∃ i : Fin k, d = i.val ∧ t = .inl i.succ.succ) ∨
      (∃ i : Fin k, i ∈ B.loops ∧ d = i.val ∧ t = .inl 0))
    (fun _ => d = 0 ∧ t = .inl 0) v
  direction_valid := by
    intro v d t
    refine Fin.cases ?_ (fun i => ?_) v
    · rintro (⟨i, rfl, _⟩ | ⟨i, _, rfl, _⟩) <;> exact i.isLt
    · rintro ⟨rfl, _⟩; exact Nat.zero_lt_one

def normalSystem {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) : SetSystem (WithHole A k) 0 where
  size := k + 2
  graph := normalPresentation B m
  reachable := by
    let G := normalPresentation B m
    have h1 : G.Reachable (0 : Fin (k + 1)).succ :=
      ⟨_, Or.inr (Or.inl rfl), .refl⟩
    have h0 : G.Reachable 0 := by
      obtain ⟨r, hr, hp⟩ := h1
      exact ⟨r, hr, hp.tail ⟨0, rfl, rfl⟩⟩
    intro v
    refine Fin.cases h0 (fun i => ?_) v
    refine Fin.cases h1 (fun j => ?_) i
    obtain ⟨r, hr, hp⟩ := h0
    exact ⟨r, hr, hp.tail ⟨j.val, Or.inl ⟨j, rfl, rfl⟩⟩⟩

def normalContext {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) : SetContext A k 0 where
  system := normalSystem B m
  one_hole := by
    change ∃! v : Fin (k + 2), IsHole ((normalPresentation B m).label v)
    refine ⟨0, ⟨⟨rfl⟩, rfl⟩, ?_⟩
    intro v
    refine Fin.cases (fun _ => rfl) (fun i h => ?_) v
    obtain ⟨h, he⟩ := h
    cases he

abbrev Data (A : RankedSet) (k : ℕ) := Boundary k × (Fin (k + 1) → A 1)

end Lax369799.ExtremalContexts
end

-- Lax369799.AlgebraicDecomposition
section
namespace Lax369799.AlgebraicDecomposition
end Lax369799.AlgebraicDecomposition
end

-- Lax369799.VariableCompression
section
namespace Lax369799.VariableCompression
end Lax369799.VariableCompression
end

-- Lax369799.DeterministicPieces
section
namespace Lax369799.DeterministicPieces
end Lax369799.DeterministicPieces
end

-- Lax369799.DeterministicNormalForms
section
namespace Lax369799.DeterministicNormalForms
end Lax369799.DeterministicNormalForms

namespace Lax369799.DeterministicNormalForms.label
end Lax369799.DeterministicNormalForms.label
end

-- Lax369799.ContextSmallification
section
namespace Lax369799.ContextSmallification
end Lax369799.ContextSmallification
end

-- Lax369799.ResolutionCompression
section
namespace Lax369799.ResolutionCompression
end Lax369799.ResolutionCompression
end

-- Lax369799.OptimalResolutions
section
namespace Lax369799.OptimalResolutions
end Lax369799.OptimalResolutions
end

-- Lax369799.ProfileSubstitution
section
namespace Lax369799.ProfileSubstitution
end Lax369799.ProfileSubstitution
end

-- Lax369799.FiniteResolutionApproximation
section
namespace Lax369799.FiniteResolutionApproximation
end Lax369799.FiniteResolutionApproximation
end

-- Lax369799.RootExpansion
section
namespace Lax369799.RootExpansion
end Lax369799.RootExpansion
end

-- Lax369799.PresentationObservations
section
namespace Lax369799.PresentationObservations
end Lax369799.PresentationObservations
end

-- Lax369799.ObservedSubstitution
section
namespace Lax369799.ObservedSubstitution
end Lax369799.ObservedSubstitution
end

-- Lax369799.RootResolutionApproximation
section
namespace Lax369799.RootResolutionApproximation
end Lax369799.RootResolutionApproximation
end

-- Lax369799.InitialResolutionApproximation
section
namespace Lax369799.InitialResolutionApproximation
end Lax369799.InitialResolutionApproximation
end

-- Lax369799.ContextResolutionApproximation
section
namespace Lax369799.ContextResolutionApproximation
end Lax369799.ContextResolutionApproximation
end

-- Lax369799.YieldContinuity
section
namespace Lax369799.YieldContinuity
end Lax369799.YieldContinuity
end

-- Lax369799.FiniteYieldContinuity
section
namespace Lax369799.FiniteYieldContinuity
end Lax369799.FiniteYieldContinuity
end

-- Lax369799.FiniteContinuityOrder
section
namespace Lax369799.FiniteContinuityOrder
end Lax369799.FiniteContinuityOrder
end

-- Lax369799.FiniteYieldMeets
section
namespace Lax369799.FiniteYieldMeets
end Lax369799.FiniteYieldMeets
end

-- Lax369799.ExpandedContinuity
section
namespace Lax369799.ExpandedContinuity

open RankedSystems (RankedSet SetSystem System)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteSyntacticAlgebra

open FiniteAcceptance

abbrev Representatives {A : RankedSet} (L : Algebras.Language A) {n : ℕ}
    (P : FiniteSystem (Carrier (Accepting L)) n) :=
  ∀ v : P.Vertex, FiniteSystem A (P.graph.label v).1

def Represents {A : RankedSet} (L : Algebras.Language A) {n : ℕ}
    (P : FiniteSystem (Carrier (Accepting L)) n) (q : Representatives L P) : Prop :=
  ∀ v, quotientMap (Accepting L) _ (q v) = (P.graph.label v).2

noncomputable def expansion {A : RankedSet} (L : Algebras.Language A) {n : ℕ}
    (P : FiniteSystem (Carrier (Accepting L)) n) (q : Representatives L P) : FiniteSystem A n :=
  flatten (withLabels P q)

end Lax369799.ExpandedContinuity
end

-- Lax369799.FiniteOrderedAlgebra
section
namespace Lax369799.FiniteOrderedAlgebra
end Lax369799.FiniteOrderedAlgebra
end

-- Lax369799.FiniteDecomposition
section
namespace Lax369799.FiniteDecomposition
end Lax369799.FiniteDecomposition

namespace Lax369799.FiniteDecomposition.piece
end Lax369799.FiniteDecomposition.piece
end

-- Lax369799.FiniteNormalForms
section
namespace Lax369799.FiniteNormalForms

open RankedSystems (RankedSet Presentation)

open Flattening (WithHole IsHole)

open FinitePresentations FiniteContexts FiniteDecomposition FiniteSyntacticAlgebra

def normalContext {A : RankedSet} {k : ℕ} (B : ExtremalContexts.Boundary k)
    (m : Fin (k + 1) → A 1) : Context A k 0 :=
  ⟨ofSetSystem (ExtremalContexts.normalContext B m).system,
    (ExtremalContexts.normalContext B m).one_hole⟩

end Lax369799.FiniteNormalForms
end

-- Lax369799.FiniteExtremal
section
namespace Lax369799.FiniteExtremal

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteSyntacticAlgebra

open ExtremalContexts (Data)

open FiniteNormalForms (normalContext)

def DataBelow {A : RankedSet} (F : ClosedProperty A) {k : ℕ}
    (x y : Data (Carrier F) k) : Prop :=
  (y.1.root → x.1.root) ∧ y.1.loops ⊆ x.1.loops ∧ ∀ i, ClassBelow F (x.2 i) (y.2 i)

noncomputable def value {A : RankedSet} {F : ClosedProperty A} (E : Algebra (Carrier F)) {k : ℕ}
    (a : Carrier F k) (x : Data (Carrier F) k) : Carrier F 0 :=
  E.eval 0 (plug (normalContext x.1 x.2) (atomic a))

def Accepts {A : RankedSet} (F : ClosedProperty A) (E : Algebra (Carrier F)) {k : ℕ}
    (a : Carrier F k) (x : Data (Carrier F) k) : Prop := AcceptingClass F (value E a x)

def IsExtremal {A : RankedSet} (F : ClosedProperty A) (E : Algebra (Carrier F)) {k : ℕ}
    (a : Carrier F k) (x : Data (Carrier F) k) : Prop :=
  Accepts F E a x ∧ ∀ y, DataBelow F y x → Accepts F E a y → DataBelow F x y

end Lax369799.FiniteExtremal
end

-- Lax369799.FiniteAutomatonProperty
section
namespace Lax369799.FiniteAutomatonProperty
end Lax369799.FiniteAutomatonProperty
end

-- Lax369799.ExpandedSyntacticAlgebra
section
namespace Lax369799.ExpandedSyntacticAlgebra

open RankedSystems (RankedSet SetSystem System trim)

open FinitePresentations FiniteContextualOrder FiniteAcceptance

open FiniteSyntacticAlgebra ExpandedContinuity

structure SyntacticAlgebra {A : RankedSet} (L : Algebras.Language A) where
  algebra : Algebra (Carrier (Accepting L))
  evaluates : ∀ n (S : FiniteSystem (FiniteSystem A) n),
    algebra.eval n (relabel (quotientMap (Accepting L)) S) =
      quotientMap (Accepting L) n (flatten S)
  continuity : ∀ {n} (P : FiniteSystem (Carrier (Accepting L)) n)
    (q : Representatives L P), Represents L P q → ∀ a : Carrier (Accepting L) n,
    ClassBelow (Accepting L) a (algebra.eval n P) ↔
      ∀ T : SetSystem A n, Morphisms.Yield (trim (expansion L P q).graph) T →
        ClassBelow (Accepting L) a (quotientMap (Accepting L) n (ofSetSystem T))

end Lax369799.ExpandedSyntacticAlgebra
end

-- Lax369799.FiniteVertexReplacement
section
namespace Lax369799.FiniteVertexReplacement
end Lax369799.FiniteVertexReplacement
end

-- Lax369799.ExpandedCertificates
section
namespace Lax369799.ExpandedCertificates
end Lax369799.ExpandedCertificates

namespace Lax369799.ExpandedCertificates.Certificate
end Lax369799.ExpandedCertificates.Certificate
end

-- Lax369799.SplitExtremal
section
namespace Lax369799.SplitExtremal

open RankedSystems (RankedSet)

open FinitePresentations FiniteContextualOrder FiniteSyntacticAlgebra

open ExtremalContexts (Boundary Data)

open FiniteExtremal (IsExtremal Accepts value)

def component {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) (i : Fin k) : FiniteSystem A 1 where
  size := k + 2
  graph := {
    label := Fin.cases ⟨k, a⟩ (fun j => ⟨1, m j⟩)
    initial := {0}
    root := fun v => v = (0 : Fin (k + 1)).succ ∨ (v = 0 ∧ B.root)
    edge := fun v d t => Fin.cases
      ((∃ j : Fin k, d = j.val ∧ t = .inl j.succ.succ) ∨
       (∃ j : Fin k, j ∈ B.loops ∧ d = j.val ∧ t = .inl 0) ∨
       (d = i.val ∧ t = .inr 0))
      (fun _ => d = 0 ∧ t = .inl 0) v
    direction_valid := by
      intro v d t
      refine Fin.cases ?_ (fun j => ?_) v
      · rintro (⟨j, rfl, _⟩ | ⟨j, _, rfl, _⟩ | ⟨rfl, _⟩)
        · exact j.isLt
        · exact j.isLt
        · exact i.isLt
      · rintro ⟨rfl, _⟩; exact Nat.zero_lt_one }

def pattern {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) : FiniteSystem (FiniteSystem A) k where
  size := k
  graph := {
    label := fun i => ⟨1, component B m a i⟩
    initial := Set.univ
    root := ∅
    edge := fun i d t => d = 0 ∧ t = .inr i
    direction_valid := by rintro i d t ⟨rfl, _⟩; exact Nat.zero_lt_one }

noncomputable def delta {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) : FiniteSystem A k := flatten (pattern B m a)

end Lax369799.SplitExtremal
end

-- Lax369799.ParallelReplacement
section
namespace Lax369799.ParallelReplacement
end Lax369799.ParallelReplacement
end

-- Lax369799.ChoicePreservingUnary
section
namespace Lax369799.ChoicePreservingUnary
end Lax369799.ChoicePreservingUnary

namespace Lax369799.ChoicePreservingUnary.Expression
end Lax369799.ChoicePreservingUnary.Expression

namespace Lax369799.ChoicePreservingUnary.Expression.choice
end Lax369799.ChoicePreservingUnary.Expression.choice

namespace Lax369799.ChoicePreservingUnary.Expression.eval
end Lax369799.ChoicePreservingUnary.Expression.eval

namespace Lax369799.ChoicePreservingUnary.Expression.leaf
end Lax369799.ChoicePreservingUnary.Expression.leaf

namespace Lax369799.ChoicePreservingUnary.Expression.step
end Lax369799.ChoicePreservingUnary.Expression.step
end

-- Lax369799.ExtremalUnaryTypes
section
namespace Lax369799.ExtremalUnaryTypes

open RankedSystems (RankedSet)

open FinitePresentations FiniteContexts FiniteContextualOrder FiniteAcceptance

open FiniteSyntacticAlgebra ExpandedSyntacticAlgebra FiniteExtremal

open ExtremalContexts (Data)

def Selected {A : RankedSet} (L : Algebras.Language A) (E : SyntacticAlgebra L)
    (b : Carrier (Accepting L) 1) : Prop :=
  ∃ (a : Carrier (Accepting L) 1) (x : Data (Carrier (Accepting L)) 1),
    IsExtremal (Accepting L) E.algebra a x ∧
      b = E.algebra.eval 1 (SplitExtremal.delta x.1 x.2 a)

end Lax369799.ExtremalUnaryTypes
end

-- Lax369799.SelectedChoicePreservation
section
namespace Lax369799.SelectedChoicePreservation
end Lax369799.SelectedChoicePreservation
end

-- Lax369799.SelectedParallel
section
namespace Lax369799.SelectedParallel
end Lax369799.SelectedParallel
end

-- Lax369799.ExpandedTransitions
section
namespace Lax369799.ExpandedTransitions

open RankedSystems (RankedSet RankedMap System)

open FinitePresentations FiniteContextualOrder FiniteAcceptance FiniteSyntacticAlgebra

open ExpandedSyntacticAlgebra UnfoldAutomata

noncomputable def automaton {A : RankedSet} (L : Algebras.Language A)
    [Fintype (Carrier (Accepting L) 1)] [Fintype (Carrier (Accepting L) 0)]
    (E : SyntacticAlgebra L)
    (D : WordCondition (Fintype.card (Carrier (Accepting L) 1))
      (Fintype.card (Carrier (Accepting L) 0))) : UnfoldAutomaton A where
  unary := Fintype.card (Carrier (Accepting L) 1)
  nullary := Fintype.card (Carrier (Accepting L) 0)
  transition := fun n a => {b |
    (∀ i, ExtremalUnaryTypes.Selected L E (AlgebraicTransitions.decodeTypes b i)) ∧
    ClassBelow (Accepting L)
    (E.algebra.eval (n + 1) (ofSetSystem (DeterministicElements.parallel
      (AlgebraicTransitions.decodeTypes b)))) (quotientMap (Accepting L) _ (atomic a))}
  leafTransition := fun a => {(Fintype.equivFin (Carrier (Accepting L) 0))
    (quotientMap (Accepting L) 0 (atomic a))}
  condition := D

noncomputable def runLabel {A : RankedSet} (L : Algebras.Language A)
    [Fintype (Carrier (Accepting L) 1)] [Fintype (Carrier (Accepting L) 0)]
    (E : SyntacticAlgebra L)
    (D : WordCondition (Fintype.card (Carrier (Accepting L) 1))
      (Fintype.card (Carrier (Accepting L) 0)))
    {S : System A 0} (r : Labelling (Fintype.card (Carrier (Accepting L) 1))
      (Fintype.card (Carrier (Accepting L) 0)) S) (v : S.val.Vertex) :
    Carrier (Accepting L) (Rank S v) :=
  if h : Rank S v = 0 then h.symm ▸
    (Fintype.equivFin (Carrier (Accepting L) 0)).symm (r.leafType v h)
  else E.algebra.eval _ (ofSetSystem (DeterministicElements.parallel
    (fun i => (Fintype.equivFin (Carrier (Accepting L) 1)).symm (r.edgeType v i))))

end Lax369799.ExpandedTransitions
end

-- Lax369799.FiniteMarkUnion
section
namespace Lax369799.FiniteMarkUnion
end Lax369799.FiniteMarkUnion
end

-- Lax369799.ContextChoices
section
namespace Lax369799.ContextChoices
end Lax369799.ContextChoices

namespace Lax369799.ContextChoices.restrict
end Lax369799.ContextChoices.restrict
end

-- Lax369799.GraphChoices
section
namespace Lax369799.GraphChoices
end Lax369799.GraphChoices

namespace Lax369799.GraphChoices.restrictRow
end Lax369799.GraphChoices.restrictRow
end

-- Lax369799.RunPresentations
section
namespace Lax369799.RunPresentations
end Lax369799.RunPresentations
end

-- Lax369799.RunAcceptance
section
namespace Lax369799.RunAcceptance

open RankedSystems (RankedSet System)

open FinitePresentations FiniteContextualOrder FiniteAcceptance FiniteSyntacticAlgebra

open ExpandedSyntacticAlgebra UnfoldAutomata ExpandedTransitions RunPresentations

def WordCorrect {A : RankedSet} (L : Algebras.Language A)
    [Fintype (Carrier (Accepting L) 1)] [Fintype (Carrier (Accepting L) 0)]
    (E : SyntacticAlgebra L)
    (D : WordCondition (Fintype.card (Carrier (Accepting L) 1))
      (Fintype.card (Carrier (Accepting L) 0))) : Prop :=
  (∀ w a, D.AcceptsFinite w a ↔ AcceptingClass (Accepting L)
    (FiniteBranchWords.value E.algebra (w.map (Fintype.equivFin (Carrier (Accepting L) 1)).symm)
      ((Fintype.equivFin (Carrier (Accepting L) 0)).symm a))) ∧
  (∀ w, D.AcceptsInfinite w ↔ AlgebraicOmegaWords.Accepts E.algebra
    {a | AcceptingClass (Accepting L) a}
    (fun n => (Fintype.equivFin (Carrier (Accepting L) 1)).symm (w n)))

section

variable {A : RankedSet} (L : Algebras.Language A)
    [Fintype (Carrier (Accepting L) 1)] [Fintype (Carrier (Accepting L) 0)]
    (E : SyntacticAlgebra L)
    (D : WordCondition (Fintype.card (Carrier (Accepting L) 1))
      (Fintype.card (Carrier (Accepting L) 0)))
    {S : System A 0} (r : Run (automaton L E D) S)

axiom accepting_run_value (hL : Algebras.UnfoldInvariantLanguage L) (hrec : Algebras.Recognizable L)
    (hD : WordCorrect L E D) (hr : r.Accepting) :
    AcceptingClass (Accepting L) (E.algebra.eval 0
      (withLabels (ofSetSystem S.val) (runLabel L E D r.toLabelling)))

end

end Lax369799.RunAcceptance
end
