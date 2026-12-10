-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

abbrev Symbol (A : RankedSet) := (n : ℕ) × A n

abbrev RankedMap (A B : RankedSet) := ∀ n, A n → B n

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

def atomic {A : RankedSet} {n : ℕ} (a : A n) : SetSystem A n where
  size := 1
  graph := {
    label := fun _ => ⟨n, a⟩
    initial := Set.univ
    root := ∅
    edge := fun _ d t => ∃ i : Fin n, d = i.val ∧ t = Sum.inr i
    direction_valid := by rintro _ _ _ ⟨i, rfl, rfl⟩; exact i.isLt }
  reachable := fun v => ⟨v, Or.inl (Set.mem_univ v), .refl⟩

noncomputable def uproot {A : RankedSet} {n : ℕ} (S : SetSystem A n) : SetSystem A n :=
  trim { S.graph with initial := S.graph.root, root := ∅ }

def plant {A : RankedSet} {n : ℕ} (S : SetSystem A n) : SetSystem A n where
  size := S.size
  graph := { S.graph with initial := ∅, root := S.graph.root ∪ S.graph.initial }
  reachable := by
    intro v
    obtain ⟨r, hr, hp⟩ := S.reachable v
    exact ⟨r, Or.inr (hr.elim Or.inr Or.inl), hp⟩

noncomputable def sum {A : RankedSet} {n : ℕ} (S T : SetSystem A n) : SetSystem A n :=
  trim {
    label := Sum.elim S.graph.label T.graph.label
    initial := Sum.elim S.graph.initial T.graph.initial
    root := Sum.elim S.graph.root T.graph.root
    edge := fun v d t => match v with
      | .inl v => ∃ t', S.graph.edge v d t' ∧ t = Sum.map Sum.inl id t'
      | .inr v => ∃ t', T.graph.edge v d t' ∧ t = Sum.map Sum.inr id t'
    direction_valid := by
      intro v d t h
      cases v with
      | inl v => obtain ⟨t', ht, _⟩ := h; exact S.graph.direction_valid v d t' ht
      | inr v => obtain ⟨t', ht, _⟩ := h; exact T.graph.direction_valid v d t' ht }

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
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

def substitution {A : RankedSet} {k : ℕ} (S : SetSystem A k) :
    RankedMap (WithHole A k) (SetSystem A) :=
  fun _ a => match a with
    | .inl a => atomic a
    | .inr ⟨h⟩ => h ▸ S

noncomputable def plug {A : RankedSet} {k n : ℕ}
    (C : SetContext A k n) (S : SetSystem A k) : SetSystem A n :=
  flatten (relabel (substitution S) C.system)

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
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.SetAlgebras
section
namespace Lax369799.SetAlgebras.SetAlgebraMorphism
end Lax369799.SetAlgebras.SetAlgebraMorphism

namespace Lax369799.SetAlgebras

open RankedSystems Morphisms Flattening

noncomputable def meetOf {A : RankedSet} (eval : ∀ n, SetSystem A n → A n)
    {n : ℕ} (a b : A n) : A n := eval n (sum (atomic a) (atomic b))

def BelowOf {A : RankedSet} (eval : ∀ n, SetSystem A n → A n)
    {n : ℕ} (a b : A n) : Prop := meetOf eval a b = a

structure SetAlgebra (A : RankedSet) where
  eval : ∀ n, SetSystem A n → A n
  unit : ∀ n (a : A n), eval n (atomic a) = a
  associative : ∀ n (S : SetSystem (SetSystem A) n),
    eval n (relabel eval S) = eval n (flatten S)
  unfold_invariant : ∀ n (S T : SetSystem A n),
    UnfoldEquivalent S T → eval n S = eval n T
  morphism : ∀ n (S T : SetSystem A n), Nonempty (Morphism S T) →
    BelowOf eval (eval n T) (eval n S)
  continuity : ∀ n (S : SetSystem A n) (a : A n),
    (∀ T, Yield S T → BelowOf eval a (eval n T)) → BelowOf eval a (eval n S)

def Below {A : RankedSet} (E : SetAlgebra A) {n : ℕ} (a b : A n) : Prop :=
  BelowOf E.eval a b

end Lax369799.SetAlgebras
end

-- Lax369799.SyntacticOrder
section
namespace Lax369799.SyntacticOrder
end Lax369799.SyntacticOrder

namespace Lax369799.SyntacticOrder.SyntacticAlgebra
end Lax369799.SyntacticOrder.SyntacticAlgebra
end

-- Lax369799.AutomatonProperty
section
namespace Lax369799.AutomatonProperty

open RankedSystems Flattening SetAlgebras

def PlantInvariant {A : RankedSet} (E : SetAlgebra A) (f : A 0) : Prop :=
  ∀ S : SetSystem A 0, Below E f (E.eval 0 S) ↔ Below E f (E.eval 0 (plant S))

def OrderSeparating {A : RankedSet} (E : SetAlgebra A) (f : A 0) : Prop :=
  ∀ n (a b : A n),
    (∀ C : SetContext A n 0,
      Below E f (E.eval 0 (plug C (atomic a))) →
      Below E f (E.eval 0 (plug C (atomic b)))) → Below E a b

end Lax369799.AutomatonProperty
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

/-- Unary component U_i, with the retained loop directions at its a-vertex. -/
def component {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) (i : Fin k) : SetSystem A 1 where
  size := k + 1
  graph := {
    label := Fin.cases ⟨k, a⟩ (fun j => ⟨1, m j.succ⟩)
    initial := {0}
    root := ∅
    edge := fun v d t => Fin.cases
      ((∃ j : Fin k, d = j.val ∧ t = .inl j.succ) ∨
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
  reachable := by
    intro v
    refine ⟨0, Or.inl rfl, ?_⟩
    refine Fin.cases Relation.ReflTransGen.refl (fun j => ?_) v
    exact Relation.ReflTransGen.refl.tail ⟨j.val, Or.inl ⟨j, rfl, rfl⟩⟩

/-- The outer presentation uses only unary labels. -/
def deltaPattern {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) : SetSystem (SetSystem A) k where
  size := k + 1
  graph := {
    label := Fin.cases ⟨1, atomic (m 0)⟩ (fun i => ⟨1, component B m a i⟩)
    initial := fun v => v ≠ 0
    root := fun v => v = 0 ∨ B.root
    edge := fun v d t => d = 0 ∧ Fin.cases
      (∃ i : Fin k, t = .inl i.succ)
      (fun i => t = .inr i) v
    direction_valid := by
      rintro v d t ⟨rfl, _⟩
      refine Fin.cases Nat.zero_lt_one (fun _ => Nat.zero_lt_one) v }
  reachable := by
    intro v
    refine ⟨v, ?_, .refl⟩
    refine Fin.cases (Or.inr (Or.inl rfl)) (fun i => Or.inl (Fin.succ_ne_zero i)) v

noncomputable def delta {A : RankedSet} {k : ℕ} (B : Boundary k)
    (m : Fin (k + 1) → A 1) (a : A k) : SetSystem A k :=
  flatten (deltaPattern B m a)

abbrev Data (A : RankedSet) (k : ℕ) := Boundary k × (Fin (k + 1) → A 1)

/-- Smaller data have more boundary marks and smaller unary values. -/
def DataBelow {A : RankedSet} (E : SetAlgebra A) {k : ℕ} (x y : Data A k) : Prop :=
  (y.1.root → x.1.root) ∧ y.1.loops ⊆ x.1.loops ∧ ∀ i, Below E (x.2 i) (y.2 i)

noncomputable def value {A : RankedSet} (E : SetAlgebra A) {k : ℕ}
    (a : A k) (x : Data A k) : A 0 :=
  E.eval 0 (plug (normalContext x.1 x.2) (atomic a))

def Accepts {A : RankedSet} (E : SetAlgebra A) (f : A 0) {k : ℕ}
    (a : A k) (x : Data A k) : Prop := Below E f (value E a x)

def IsExtremal {A : RankedSet} (E : SetAlgebra A) (f : A 0) {k : ℕ}
    (a : A k) (x : Data A k) : Prop :=
  Accepts E f a x ∧ ∀ y, DataBelow E y x → Accepts E f a y → DataBelow E x y

axiom delta_below {A : RankedSet} (E : SetAlgebra A) (f : A 0)
    (hp : PlantInvariant E f) (hs : OrderSeparating E f) {k : ℕ} (hk : 2 ≤ k)
    (x : Data A k) (a : A k) (hx : IsExtremal E f a x) :
    Below E (E.eval k (delta x.1 x.2 a)) a

end Lax369799.ExtremalContexts
end
