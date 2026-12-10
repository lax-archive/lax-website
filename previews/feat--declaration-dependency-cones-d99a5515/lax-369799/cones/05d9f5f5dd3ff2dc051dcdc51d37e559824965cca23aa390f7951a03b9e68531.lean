-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.Order.CompleteLattice.Basic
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

end Lax369799.RankedSystems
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

end Lax369799.Morphisms
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems

structure TransitionSystem (P : Type) where
  size : ℕ
  initial : Fin size
  edge : Fin size → Fin size → Prop
  valuation : Fin size → Set P
  reachable : ∀ v, Relation.ReflTransGen edge initial v

abbrev TransitionSystem.Vertex {P : Type} (S : TransitionSystem P) := Fin S.size

end Lax369799.TransitionSystems
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding

open RankedSystems Morphisms TransitionSystems

abbrev TransitionAlphabet (P : Type) : RankedSet := fun _ => Set P

noncomputable def decode {P : Type} (S : System (TransitionAlphabet P) 0) :
    TransitionSystem P where
  size := S.val.size
  initial := Classical.choose S.property.1
  edge := fun v w => ∃ d, S.val.graph.edge v d (.inl w)
  valuation := fun v => (S.val.graph.label v).2
  reachable := by
    intro v
    obtain ⟨r, hr, hp⟩ := S.val.reachable v
    have hi := Classical.choose_spec S.property.1
    rcases hr with hr | hr
    · rw [hi] at hr
      have he : r = Classical.choose S.property.1 := hr
      subst r
      exact hp
    · rw [S.property.2.1] at hr
      exact False.elim hr

def Isomorphic {P : Type} (S T : TransitionSystem P) : Prop :=
  ∃ e : S.Vertex ≃ T.Vertex, e S.initial = T.initial ∧
    (∀ v, S.valuation v = T.valuation (e v)) ∧
    ∀ v w, S.edge v w ↔ T.edge (e v) (e w)

def RankedBisimilar {P : Type} (S T : System (TransitionAlphabet P) 0) : Prop :=
  Relation.EqvGen (fun U V => UnfoldEquivalent U.val V.val ∨
    Isomorphic (decode U) (decode V)) S T

end Lax369799.TransitionEncoding
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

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

/-- The flattening relation avoids making a choice of proof of determinism. -/
def SystemFlattening {A : RankedSet} {n : ℕ}
    (S : System (System A) n) (T : System A n) : Prop :=
  T.val = flatten (relabel (fun _ U => U.val) S.val)

end Lax369799.Flattening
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

-- Lax369799.BisimAutomata
section
namespace Lax369799.BisimAutomata

open RankedSystems Algebras UnfoldAutomata TransitionEncoding

def Duplicate {H : Type} {n m : ℕ} (b : Fin n → H) : Fin (n * m) → H :=
  fun i => b i.divNat

def IsBisimAutomaton {P : Type} (M : UnfoldAutomaton (TransitionAlphabet P)) : Prop :=
  ∀ (ν : Set P) (n : ℕ) (b : Fin (n + 1) → Fin M.unary),
    b ∈ M.transition n ν → ∀ m, 0 < m →
      ∃ (k : ℕ) (h : (n + 1) * m = k + 1),
        (fun i => Duplicate b (Fin.cast h.symm i)) ∈ M.transition k ν

end Lax369799.BisimAutomata
end

-- Lax369799.ModalMuCalculus
section
namespace Lax369799.ModalMuCalculus
end Lax369799.ModalMuCalculus

namespace Lax369799.ModalMuCalculus.Formula
end Lax369799.ModalMuCalculus.Formula

namespace Lax369799.ModalMuCalculus.Formula.bot
end Lax369799.ModalMuCalculus.Formula.bot

namespace Lax369799.ModalMuCalculus.Formula.box
end Lax369799.ModalMuCalculus.Formula.box

namespace Lax369799.ModalMuCalculus.Formula.conj
end Lax369799.ModalMuCalculus.Formula.conj

namespace Lax369799.ModalMuCalculus.Formula.diamond
end Lax369799.ModalMuCalculus.Formula.diamond

namespace Lax369799.ModalMuCalculus.Formula.disj
end Lax369799.ModalMuCalculus.Formula.disj

namespace Lax369799.ModalMuCalculus.Formula.eval
end Lax369799.ModalMuCalculus.Formula.eval

namespace Lax369799.ModalMuCalculus.Formula.mu
end Lax369799.ModalMuCalculus.Formula.mu

namespace Lax369799.ModalMuCalculus.Formula.negProposition
end Lax369799.ModalMuCalculus.Formula.negProposition

namespace Lax369799.ModalMuCalculus.Formula.nu
end Lax369799.ModalMuCalculus.Formula.nu

namespace Lax369799.ModalMuCalculus.Formula.proposition
end Lax369799.ModalMuCalculus.Formula.proposition

namespace Lax369799.ModalMuCalculus.Formula.top
end Lax369799.ModalMuCalculus.Formula.top

namespace Lax369799.ModalMuCalculus.Formula.variable
end Lax369799.ModalMuCalculus.Formula.variable
end

-- Lax369799.FinitePresentations
section
namespace Lax369799.FinitePresentations
end Lax369799.FinitePresentations

namespace Lax369799.FinitePresentations.FiniteSystem
end Lax369799.FinitePresentations.FiniteSystem

namespace Lax369799.FinitePresentations.PresentationIso
end Lax369799.FinitePresentations.PresentationIso

namespace Lax369799.FinitePresentations.sumPresentation
end Lax369799.FinitePresentations.sumPresentation
end

-- Lax369799.Resolutions
section
namespace Lax369799.Resolutions
end Lax369799.Resolutions

namespace Lax369799.Resolutions.FlattenResolution
end Lax369799.Resolutions.FlattenResolution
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

-- Lax369799.SupportedSystems
section
namespace Lax369799.SupportedSystems

open RankedSystems (RankedSet RankedMap)

open FinitePresentations

def FullySupported {A : RankedSet} {n : ℕ} (S : RankedSystems.System A n) : Prop :=
  ∀ i : Fin n, ∃ v d, S.val.graph.edge v d (.inr i)

abbrev System (A : RankedSet) (n : ℕ) := {S : RankedSystems.System A n // FullySupported S}

def forget {A : RankedSet} : RankedMap (System A) (RankedSystems.System A) := fun _ S => S.val

def relabel {A B : RankedSet} (f : RankedMap A B) {n : ℕ} (S : System A n) : System B n :=
  ⟨RankedSystems.relabelSystem f S.val, S.property⟩

def atomic {A : RankedSet} {n : ℕ} (a : A n) : System A n :=
  ⟨RankedSystems.atomicSystem a, fun i => ⟨(0 : Fin 1), i.val, i, rfl, rfl⟩⟩

def forgetPattern {A : RankedSet} {n : ℕ} (S : System (System A) n) :
    RankedSystems.System (RankedSystems.System A) n :=
  RankedSystems.relabelSystem forget S.val

end Lax369799.SupportedSystems
end

-- Lax369799.SupportedAlgebras
section
namespace Lax369799.SupportedAlgebras

open RankedSystems (RankedSet RankedMap RankwiseFinite)

open SupportedSystems Morphisms

structure Algebra (A : RankedSet) where
  eval : ∀ n, System A n → A n
  isomorphic : ∀ n (S T : System A n), Isomorphic S.val.val T.val.val → eval n S = eval n T
  unit : ∀ n (a : A n), eval n (atomic a) = a
  associative : ∀ n (S : System (System A) n) (T : System A n),
    Flattening.SystemFlattening (forgetPattern S) T.val →
      eval n (relabel eval S) = eval n T

def Recognizes {A B : RankedSet} (E : Algebra B) (η : RankedMap A B)
    (F : Set (B 0)) (L : Algebras.Language A) : Prop :=
  ∀ T : System A 0, T.val ∈ L ↔ E.eval 0 (relabel η T) ∈ F

def Recognizable {A : RankedSet} (L : Algebras.Language A) : Prop :=
  ∃ (B : RankedSet) (E : Algebra B) (η : RankedMap A B) (F : Set (B 0)),
    RankwiseFinite B ∧ Recognizes E η F L

end Lax369799.SupportedAlgebras
end

-- Lax369799.BisimAutomatonTheorem
section
namespace Lax369799.BisimAutomatonTheorem

open RankedSystems Algebras UnfoldAutomata TransitionEncoding BisimAutomata

/-- The clone automaton admits an accepting run on each accepted presentation. -/
axiom bisim_automaton_runs {P : Type} [Finite P]
    (L : Language (TransitionAlphabet P))
    (hL : ∀ S T, RankedBisimilar S T → (S ∈ L ↔ T ∈ L))
    (hA : SupportedAlgebras.Recognizable L) :
    ∃ M : UnfoldAutomaton (TransitionAlphabet P),
      IsBisimAutomaton M ∧ UnfoldAutomata.Recognizes M L ∧
        ∀ S ∈ L, ∃ r : Run M S, r.Accepting

end Lax369799.BisimAutomatonTheorem
end
