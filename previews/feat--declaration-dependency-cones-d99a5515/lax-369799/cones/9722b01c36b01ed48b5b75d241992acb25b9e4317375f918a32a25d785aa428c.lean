-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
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

def Recognizes {A B : RankedSet} (E : Algebra B) (η : RankedMap A B)
    (F : Set (B 0)) (L : Language A) : Prop :=
  ∀ T, T ∈ L ↔ E.eval 0 (relabelSystem η T) ∈ F

def Recognizable {A : RankedSet} (L : Language A) : Prop :=
  ∃ (B : RankedSet) (E : Algebra B) (η : RankedMap A B) (F : Set (B 0)),
    RankwiseFinite B ∧ Recognizes E η F L

end Lax369799.Algebras
end

-- Lax369799.PolynomialContexts
section
namespace Lax369799.PolynomialContexts
end Lax369799.PolynomialContexts

namespace Lax369799.PolynomialContexts.Polynomial
end Lax369799.PolynomialContexts.Polynomial
end

-- Lax369799.NonemptyPowersets
section
namespace Lax369799.NonemptyPowersets
end Lax369799.NonemptyPowersets
end

-- Lax369799.RecognitionProjection
section
namespace Lax369799.RecognitionProjection
end Lax369799.RecognitionProjection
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

-- Lax369799.MonadicSecondOrder
section
namespace Lax369799.MonadicSecondOrder
end Lax369799.MonadicSecondOrder

namespace Lax369799.MonadicSecondOrder.Formula
end Lax369799.MonadicSecondOrder.Formula

namespace Lax369799.MonadicSecondOrder.Formula.disj
end Lax369799.MonadicSecondOrder.Formula.disj

namespace Lax369799.MonadicSecondOrder.Formula.edge
end Lax369799.MonadicSecondOrder.Formula.edge

namespace Lax369799.MonadicSecondOrder.Formula.equal
end Lax369799.MonadicSecondOrder.Formula.equal

namespace Lax369799.MonadicSecondOrder.Formula.eval
end Lax369799.MonadicSecondOrder.Formula.eval

namespace Lax369799.MonadicSecondOrder.Formula.existsSet
end Lax369799.MonadicSecondOrder.Formula.existsSet

namespace Lax369799.MonadicSecondOrder.Formula.existsVertex
end Lax369799.MonadicSecondOrder.Formula.existsVertex

namespace Lax369799.MonadicSecondOrder.Formula.initial
end Lax369799.MonadicSecondOrder.Formula.initial

namespace Lax369799.MonadicSecondOrder.Formula.member
end Lax369799.MonadicSecondOrder.Formula.member

namespace Lax369799.MonadicSecondOrder.Formula.neg
end Lax369799.MonadicSecondOrder.Formula.neg

namespace Lax369799.MonadicSecondOrder.Formula.proposition
end Lax369799.MonadicSecondOrder.Formula.proposition
end

-- Lax369799.SetLogic
section
namespace Lax369799.SetLogic

open TransitionSystems

inductive Formula (P : Type) : Type → Type 1
  | subset {X} : X → X → Formula P X
  | initial {X} : X → Formula P X
  | proposition {X} : P → X → Formula P X
  | edge {X} : X → X → Formula P X
  | neg {X} : Formula P X → Formula P X
  | disj {X} : Formula P X → Formula P X → Formula P X
  | existsSet {X} : Formula P (Option X) → Formula P X

def Formula.eval {P : Type} (S : TransitionSystem P) :
    {X : Type} → Formula P X → (X → Set S.Vertex) → Prop
  | _, .subset x y, σ => σ x ⊆ σ y
  | _, .initial x, σ => S.initial ∈ σ x
  | _, .proposition p x, σ => ∀ v ∈ σ x, p ∈ S.valuation v
  | _, .edge x y, σ => ∃ v ∈ σ x, ∃ w ∈ σ y, S.edge v w
  | _, .neg φ, σ => ¬ φ.eval S σ
  | _, .disj φ ψ, σ => φ.eval S σ ∨ ψ.eval S σ
  | _, .existsSet φ, σ => ∃ U, φ.eval S (Option.elim · U σ)

end Lax369799.SetLogic
end

-- Lax369799.SetLogicTranslation
section
namespace Lax369799.SetLogicTranslation
end Lax369799.SetLogicTranslation

namespace Lax369799.SetLogicTranslation.translate
end Lax369799.SetLogicTranslation.translate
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

end Lax369799.TransitionEncoding
end

-- Lax369799.SetLogicRecognition
section
namespace Lax369799.SetLogicRecognition

open RankedSystems Algebras SetLogic TransitionEncoding

abbrev Alphabet (P X : Type) : RankedSet := fun _ => Set P × Set X

noncomputable def language {P X : Type} (φ : Formula P X) : Language (Alphabet P X) :=
  {S | φ.eval (decode (relabelSystem (fun _ a => a.1) S))
    (fun x v => x ∈ (S.val.graph.label v).2.2)}

structure AtomicRecognizable (P : Type) : Prop where
  subset : ∀ (X : Type) [Finite X] (x y : X), Recognizable (language (Formula.subset (P := P) x y))
  initial : ∀ (X : Type) [Finite X] (x : X), Recognizable (language (Formula.initial (P := P) x))
  proposition : ∀ (X : Type) [Finite X] (p : P) (x : X), Recognizable (language (Formula.proposition p x))
  edge : ∀ (X : Type) [Finite X] (x y : X), Recognizable (language (Formula.edge (P := P) x y))

axiom recognizable {P X : Type} [Finite X] (h : AtomicRecognizable P) (φ : Formula P X) :
    Recognizable (language φ)

end Lax369799.SetLogicRecognition
end
