-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax793645.ConstructionData
section
namespace Lax793645.ConstructionData.Frames.ImageRipe
end Lax793645.ConstructionData.Frames.ImageRipe

namespace Lax793645.ConstructionData.Frames.IndependentParade
end Lax793645.ConstructionData.Frames.IndependentParade

namespace Lax793645.ConstructionData.Frames.OneAlgebraicRows
end Lax793645.ConstructionData.Frames.OneAlgebraicRows

namespace Lax793645.ConstructionData.Frames.OneAnalyticParameters
end Lax793645.ConstructionData.Frames.OneAnalyticParameters

namespace Lax793645.ConstructionData.Frames.OneBranchAt
end Lax793645.ConstructionData.Frames.OneBranchAt

namespace Lax793645.ConstructionData.Frames.OneDurable
end Lax793645.ConstructionData.Frames.OneDurable

namespace Lax793645.ConstructionData.Frames.OneEarnsScore
end Lax793645.ConstructionData.Frames.OneEarnsScore

namespace Lax793645.ConstructionData.Frames.OneEntered
end Lax793645.ConstructionData.Frames.OneEntered

namespace Lax793645.ConstructionData.Frames.OneGenericBeams
end Lax793645.ConstructionData.Frames.OneGenericBeams

namespace Lax793645.ConstructionData.Frames.OneLead
end Lax793645.ConstructionData.Frames.OneLead

namespace Lax793645.ConstructionData.Frames.OneLoupe
end Lax793645.ConstructionData.Frames.OneLoupe

namespace Lax793645.ConstructionData.Frames.OneNascent
end Lax793645.ConstructionData.Frames.OneNascent

namespace Lax793645.ConstructionData.Frames.OnePhaseReady
end Lax793645.ConstructionData.Frames.OnePhaseReady

namespace Lax793645.ConstructionData.Frames.OnePlanted
end Lax793645.ConstructionData.Frames.OnePlanted

namespace Lax793645.ConstructionData.Frames.OnePreparationAllows
end Lax793645.ConstructionData.Frames.OnePreparationAllows

namespace Lax793645.ConstructionData.Frames.OneProtectedVolley
end Lax793645.ConstructionData.Frames.OneProtectedVolley

namespace Lax793645.ConstructionData.Frames.OneSage
end Lax793645.ConstructionData.Frames.OneSage

namespace Lax793645.ConstructionData.Frames.OneScalarRecipe
end Lax793645.ConstructionData.Frames.OneScalarRecipe

namespace Lax793645.ConstructionData.Frames.OneShipped
end Lax793645.ConstructionData.Frames.OneShipped

namespace Lax793645.ConstructionData.Frames.OneVeil
end Lax793645.ConstructionData.Frames.OneVeil

namespace Lax793645.ConstructionData.Frames.PairCode
end Lax793645.ConstructionData.Frames.PairCode

namespace Lax793645.ConstructionData.Frames.TensorIdentities
end Lax793645.ConstructionData.Frames.TensorIdentities

namespace Lax793645.ConstructionData.Frames.oneNominalCoordinates
end Lax793645.ConstructionData.Frames.oneNominalCoordinates

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.ProjData
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.ProjData

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.SubLaw
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.SubLaw

namespace Lax793645.ConstructionData.Frames.ImageLeafMixture.strength
end Lax793645.ConstructionData.Frames.ImageLeafMixture.strength

namespace Lax793645.ConstructionData.Frames.OneParameters.Complete
end Lax793645.ConstructionData.Frames.OneParameters.Complete

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.Holes.graph
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.Holes.graph

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.PredictionClass.active
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.PredictionClass.active

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.PredictionClass.compatible
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.PredictionClass.compatible

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.Critic
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.Critic

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.DualCoefficients
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.DualCoefficients

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.Jubilee
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.Jubilee

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.DualAnalysis.RhymeSet
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.DualAnalysis.RhymeSet

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.DualAnalysis.reports
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.StatusAnalysis.DualAnalysis.reports

set_option autoImplicit false

set_option maxHeartbeats 1500000

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix

abbrev F := ZMod 2

abbrev Vec (I : Type) := I → F

abbrev Mat (I J : Type) := Matrix I J F

abbrev Space (V : Type) [AddCommGroup V] [Module F V] := Submodule F V

section Linear

variable {I J K L R S : Type} [Fintype I] [Fintype J]

def evmat (M : Mat I J) (x : Vec I) (y : Vec J) := dotProduct x (M *ᵥ y)

def mpair (M : Mat I J) : Mat I J →ₗ[F] F where
  toFun A := ∑ i, ∑ j, M i j * A i j
  map_add' A B := by simp only [Matrix.add_apply,mul_add,Finset.sum_add_distrib]
  map_smul' b A := by
    simp only [Matrix.smul_apply, smul_eq_mul,RingHom.id_apply,Finset.mul_sum,mul_left_comm b]

theorem mpair_comm (M A : Mat I J) : mpair M A = mpair A M := by
  dsimp [mpair]
  simp only [mul_comm]

/-- Apply frame maps to the two factors of every tensor. -/
def liftM (P : Mat K I) (Q : Mat L J) : Mat I J →ₗ[F] Mat K L where
  toFun A := P* A* Qᵀ
  map_add' A B := by rw [Matrix.mul_add,Matrix.add_mul]
  map_smul' b A := by simp only [Matrix.mul_smul, Matrix.smul_mul,RingHom.id_apply]

variable [Fintype K] [Fintype L]

end Linear

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module Submodule LinearMap Function

abbrev dim (V : Type) [AddCommGroup V] [Module F V] := finrank F V

variable {V W U V' : Type}

variable [AddCommGroup V] [Module F V] [AddCommGroup W] [Module F W]

variable [AddCommGroup U] [Module F U] [AddCommGroup V'] [Module F V']

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Function

section Generic

variable {V W U : Type}
  [AddCommGroup V] [Module F V] [AddCommGroup W] [Module F W]
  [AddCommGroup U] [Module F U]

end Generic

variable {I J K : Type}

variable [Fintype I] [Fintype J]

/-- A coordinate set of basis vectors of a subspace arranged as columns. -/
def pack (S : Space (Vec I)) : Mat I (Fin (dim S)) :=
  let E : Vec (Fin (dim S)) ≃ₗ[F] S := LinearEquiv.ofFinrankEq (Vec (Fin (dim S))) S (by
    rw [finrank_pi]; simp)
  LinearMap.toMatrix' (S.subtype ∘ₗ E.toLinearMap)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule Module

open scoped BigOperators

noncomputable section

variable {S T : Type} [Fintype S] [Fintype T]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames.CycleGeometry

open scoped BigOperators

noncomputable section

abbrev Tag := Fin

abbrev Comp (g : ℕ) :=
  {e : Tag g × Tag g // e.1 < e.2 ∧ (SimpleGraph.cycleGraph g).Adj e.1 e.2}

def edge {g : ℕ} (l d : Tag g) (h : (SimpleGraph.cycleGraph g).Adj l d) : Comp g :=
  if hl : l < d then ⟨(l,d),hl,h⟩ else
    ⟨(d,l),lt_of_le_of_ne (le_of_not_gt hl) h.ne.symm,h.symm⟩

theorem edge_eq {g : ℕ} {l d : Tag g} (h : l < d)
    (ha : (SimpleGraph.cycleGraph g).Adj l d) : edge l d ha=⟨(l,d),h,ha⟩ := by
  simp [edge,h]

theorem edge_symm {g : ℕ} {l d : Tag g} (h : (SimpleGraph.cycleGraph g).Adj l d) :
    edge l d h=edge d l h.symm := by
  rcases lt_or_gt_of_ne h.ne with e|e
  · simp [edge,e,not_lt.mpr e.le]
  · simp [edge,e,not_lt.mpr e.le]

def inc {g : ℕ} (e : Comp g) (l : Tag g) := e.val.1=l ∨ e.val.2=l

theorem inc_edge_iff {g : ℕ} {l d x : Tag g} (h : (SimpleGraph.cycleGraph g).Adj l d) :
    inc (edge l d h) x ↔ l=x ∨ d=x := by
  by_cases e : l< d <;> simp [inc,edge,e,or_comm]

def next {g : ℕ} (l : Tag g) : Tag g :=
  ⟨(l.val+1)%g,Nat.mod_lt _ (by have := l.isLt; omega)⟩

theorem next_eq_add {g : ℕ} [NeZero g] (l : Tag g) : next l=l+1 := by
  apply Fin.ext
  simp [next,Fin.val_add,Nat.add_mod_mod]

theorem adjacent_next {g : ℕ} (hg : 2≤ g) (l : Tag g) :
    (SimpleGraph.cycleGraph g).Adj l (next l) := by
  rcases g with _|_|k
  · omega
  · omega
  rw [next_eq_add,SimpleGraph.cycleGraph_adj]
  exact Or.inr (add_sub_cancel_left l 1)

def forward {g : ℕ} (hg : 2≤ g) (l : Tag g) : Comp g := edge l (next l) (adjacent_next hg l)

theorem inc_forward {g : ℕ} (hg : 2≤ g) (l t : Tag g) :
    inc (forward hg l) t ↔ l=t ∨ next l=t := inc_edge_iff _

theorem forward_injective {g : ℕ} (hg : 3≤ g) : Function.Injective (forward (by omega : 2≤ g)) := by
  have : NeZero g := ⟨by omega⟩
  intro l d he
  have h1 : inc (forward (by omega : 2≤ g) d) l := by
    rw [←he]; exact (inc_forward _ _ _).mpr (Or.inl rfl)
  have h2 : inc (forward (by omega : 2≤ g) d) (next l) := by
    rw [←he]; exact (inc_forward _ _ _).mpr (Or.inr rfl)
  rcases (inc_forward _ _ _).mp h1 with h|h
  · exact h.symm
  rcases (inc_forward _ _ _).mp h2 with h'|h'
  · simp only [next_eq_add] at h h'
    have hx : d+1+1=d := by rw [h,←h']
    have hx' : d+(1+1)=d+0 := by simpa only [add_assoc,add_zero] using hx
    have hz := congrArg Fin.val (add_left_cancel hx')
    change (1%g+1%g)%g=0 at hz
    rw [Nat.mod_eq_of_lt (by omega : 1< g),Nat.mod_eq_of_lt (by omega : 1+1< g)] at hz
    omega
  simp only [next_eq_add] at h'
  exact add_right_cancel h'.symm

theorem forward_surjective {g : ℕ} (hg : 2≤ g) : Function.Surjective (forward hg) := by
  rcases g with _|_|k
  · omega
  · omega
  rintro ⟨⟨l,d⟩,hlt,ha⟩
  rcases SimpleGraph.cycleGraph_adj.mp ha with h|h
  · have hd : next d=l := by rw [next_eq_add]; simpa only [add_comm] using (sub_eq_iff_eq_add.mp h).symm
    refine ⟨d,?_⟩
    unfold forward
    simp only [hd]
    rw [edge_symm,edge_eq hlt]
  · have hl : next l=d := by rw [next_eq_add]; simpa only [add_comm] using (sub_eq_iff_eq_add.mp h).symm
    refine ⟨l,?_⟩
    unfold forward
    simp only [hl]
    rw [edge_eq hlt]

def forwardEquiv {g : ℕ} (hg : 3≤ g) : Tag g ≃ Comp g :=
  Equiv.ofBijective (forward (by omega : 2≤ g))
    ⟨forward_injective hg,forward_surjective (by omega)⟩

/-- A total outgoing projection, including the empty one-tag geometry. -/
def outgoingMap {g : ℕ} {V : Type*} [AddCommGroup V] [Module (ZMod 2) V]
    (l : Tag g) : (Comp g → V) →ₗ[ZMod 2] V :=
  if hg : 2≤ g then LinearMap.proj (forward hg l) else 0

/-- The starting vertex of an edge in the matching obtained by deleting t. -/
def matchingVertex {g : ℕ} (t : Tag g) (i : Fin ((g-1)/2)) : Tag g :=
  ⟨2* i.val+1,by have := i.isLt; omega⟩+t

def matchingMap {g : ℕ} {V : Type*} [AddCommGroup V] [Module (ZMod 2) V]
    (t : Tag g) : (Comp g → V) →ₗ[ZMod 2] V :=
  ∑ i : Fin ((g-1)/2),outgoingMap (matchingVertex t i)

end

end Lax793645.ConstructionData.Frames.CycleGeometry

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

abbrev Tag := Fin

abbrev Comp := Lax793645.ConstructionData.Frames.CycleGeometry.Comp

def inc {g : ℕ} (e : Comp g) (l : Tag g) := e.val.1=l ∨ e.val.2=l

instance {g : ℕ} (e : Comp g) (l : Tag g) : Decidable (inc e l) :=
  inferInstanceAs (Decidable (_ ∨ _))

abbrev TagStar {g : ℕ} (l : Tag g) := {e : Comp g // inc e l}

variable {g : ℕ}

/-- A private ordinary block belongs only to its owner.  Empty degenerate
geometries retain no ordinary block. -/
def allowed (d l : Tag g) := 1< g ∧ d=l

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Finset

/-- Construction parameters that affect dimensions (except n,N). j = selector degree;
r = number of ordered tester pairs in a tester. J, h mix and channel indices. -/
structure Shape where
  g : ℕ
  b : ℕ
  j : ℕ
  J : ℕ
  r : ℕ
  h : ℕ

abbrev Block (g : ℕ) := (Tag g × Tag g) ⊕ Fin 3

namespace Block

variable {g : ℕ}

abbrev O (d t : Tag g) : Block g := .inl (d,t)

abbrev S : Block g := .inr 0

abbrev sharp : Block g := .inr 1

abbrev Z : Block g := .inr 2

end Block

abbrev BaseIdx (g n : ℕ) := Block g × Fin n

abbrev Base (g n : ℕ) := Vec (BaseIdx g n)

abbrev AIdx (g n : ℕ) := Option (BaseIdx g n)

abbrev Label (b : ℕ) := Vec (Fin b)

abbrev SelIdx (b j : ℕ) := { m : Finset (Fin b) // m.card ≤ j }

abbrev Row (p : Shape) (n : ℕ) := SelIdx p.b p.j × AIdx p.g n

abbrev Ray (p : Shape) (n : ℕ) := Vec (Row p n)

abbrev Moment (p : Shape) (n : ℕ) := Mat (Row p n) (Row p n)

def psize (p : Shape) := Fintype.card (SelIdx p.b p.j)

def emptySel {b j} : SelIdx b j := ⟨∅,by simp⟩

def selV {b} (j) (s : Label b) : Vec (SelIdx b j) := fun x => ∏ i ∈ x.val, s i

def baseV {g n} (z : Base g n) : Vec (AIdx g n) := Option.elim' 1 z

variable (p : Shape)

variable {n : ℕ}

/-- Embedding of the affine coordinate space at a fixed label. -/
def putLab (n : ℕ) (s : Label p.b) : Vec (AIdx p.g n) →ₗ[F] Ray p n where
  toFun z r := selV p.j s r.1 * z r.2
  map_add' z w := by ext; simp only [Pi.add_apply,mul_add]
  map_smul' b z := by ext; simp only [Pi.smul_apply,RingHom.id_apply,smul_eq_mul]; ring

def point (s : Label p.b) (z : Base p.g n) : Ray p n := putLab p n s (baseV z)

def mom (s : Label p.b) (z : Base p.g n) : Moment p n := vecMulVec (point p s z) (point p s z)

variable {p}

/-- Cut profiles in the direct sum over unordered components. -/
abbrev Profile (p : Shape) (n : ℕ) := Comp p.g → Moment p n

def cut (p : Shape) (n : ℕ) : (Tag p.g → Moment p n) →ₗ[F] Profile p n where
  toFun w e := w e.val.1 + w e.val.2
  map_add' w w' := by
    funext e
    simp only [Pi.add_apply]
    ac_rfl
  map_smul' b w := by funext; simp only [Pi.smul_apply, RingHom.id_apply, smul_add]

/-- Single star atoms as profiles in ambient coordinates. -/
def atom (p : Shape) (l : Tag p.g) (s : Label p.b) (z : Base p.g n) : Profile p n :=
  cut p n (Pi.single l (mom p s z))

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

variable {S T : Type} [Fintype S] [Fintype T]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Finset

variable {b : ℕ}

def monoBit (s : Label b) (S : Finset (Fin b)) := ∏ i ∈ S, s i

variable {p : Shape} {n : ℕ}

def labMat (p : Shape) (n) (s : Label p.b) :
    Mat (Row p n) (AIdx p.g n) :=
  Matrix.of (fun v i => if v.2=i then monoBit s v.1.val else 0)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

theorem mpair_add {I J : Type} [Fintype I] [Fintype J] (A B M : Mat I J) :
    mpair (A+B) M = mpair A M + mpair B M := by rw [mpair_comm,map_add,mpair_comm M,mpair_comm M]

theorem mpair_smul {I J : Type} [Fintype I] [Fintype J] (b : F) (A M : Mat I J) :
    mpair (b • A) M = b * mpair A M := by rw [mpair_comm,map_smul,mpair_comm M, smul_eq_mul]

variable (p : Shape)

def pick (n : ℕ) (u : SelIdx p.b p.j) (d : Block p.g) (i : ℕ) : Ray p n :=
  if h : i < n then Pi.single (u,some (d,⟨i,h⟩)) 1 else 0

def testM (n : ℕ) (d : Block p.g) : Moment p n :=
  ∑ i : Fin p.r, vecMulVec (pick p n emptySel d (2* i.val))
    (pick p n emptySel d (2* i.val+1))

def etab (n) (d : Block p.g) : Moment p n →ₗ[F] F := mpair (testM p n d)

/-- The ordinary functional reads each owner's outgoing cycle component. -/
def roleT (n : ℕ) (t : Tag p.g) : Profile p n →ₗ[F] F :=
  ∑ l : Tag p.g, etab p n (Block.O l t) ∘ₗ
    Lax793645.ConstructionData.Frames.CycleGeometry.outgoingMap l

def role (n : ℕ) := ∑ t : Tag p.g, roleT p n t

/-- The shared functional sums the matching obtained by deleting t. -/
def sharedT (n : ℕ) (t : Tag p.g) : Profile p n →ₗ[F] F :=
  etab p n Block.S ∘ₗ Lax793645.ConstructionData.Frames.CycleGeometry.matchingMap t

def sharpPick (n : ℕ) (a : Fin p.b) (i : Fin n) : Ray p n :=
  if h : 1 ≤ p.j then pick p n ⟨{a},by simp [h]⟩ Block.sharp i.val else 0

def sharpM (n : ℕ) (Y : Fin p.b → Mat (Fin n) (Fin n)) : Moment p n :=
  ∑ a : Fin p.b, ∑ i : Fin n, ∑ j : Fin n,
    Y a i j • (vecMulVec (sharpPick p n a i) (pick p n emptySel Block.sharp j.val) +
      vecMulVec (pick p n emptySel Block.sharp i.val) (sharpPick p n a j))

def selfM (n) (Y : Fin p.b → Mat (Fin n) (Fin n)) : Moment p n :=
  ((∑ d : Tag p.g, ∑ t : Tag p.g, testM p n (Block.O d t)) +
    testM p n Block.S) + sharpM p n Y

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module Function

open scoped BigOperators

variable {U V I J K T : Type} [Fintype U] [Fintype V] [Fintype I] [Fintype J]
    [Fintype K] [Fintype T]

def embedMat [DecidableEq U] (f : I → U) : Mat U I := Matrix.of (fun i j => if i=f j then 1 else 0)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

variable {p : Shape} {n : ℕ}

def blockA (p : Shape) (n : ℕ) (B : Block p.g) : Mat (AIdx p.g n) (Fin n) :=
  embedMat (fun i => some (B,i))

def blockRay (p : Shape) (n : ℕ) (s : Label p.b) (B : Block p.g) : Mat (Row p n) (Fin n) :=
  labMat p n s * blockA p n B

def pullM {I J V U : Type} [Fintype V] [Fintype U] (P : Mat V I) (Q : Mat U J) :
    Mat V U →ₗ[F] Mat I J := liftM Pᵀ Qᵀ

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

namespace HadwigerMatching

universe u

variable {V : Type u}

end HadwigerMatching

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open HadwigerMatching Finset

variable {A V : Type*}

structure Holes (A : Type*) where
  rel : A → A → Prop
  sym {x y : A} : rel x y → rel y x
  irr (x : A) : ¬ rel x x
  ntri {x y z : A} : rel x y → rel y z → ¬ rel x z

namespace Holes

variable (H : Holes A)

end Holes

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

structure Mixer (p : Shape) (n : ℕ) where
  mixL : Fin p.J → Comp p.g → Comp p.g → Moment p n
  mixR : Fin p.J → Comp p.g → Comp p.g → Moment p n
  mixM : Fin p.b → Mat (Fin n) (Fin n)

abbrev Pdual (p : Shape) (n : ℕ) := Profile p n →ₗ[F] F

def linTensor {V : Type} [AddCommGroup V] [Module F V] (a b : V →ₗ[F] F) : V →ₗ[F] V →ₗ[F] F :=
  a.smulRight b

variable {p : Shape} {n N : ℕ}

def T0 (p : Shape) (n : ℕ) : Profile p n →ₗ[F] Pdual p n :=
  linTensor (role p n) (role p n) +
    ∑ i : Tag p.g, (linTensor (roleT p n i) (sharedT p n i) +
      linTensor (sharedT p n i) (roleT p n i))

def B1 (m : Mixer p n) : Profile p n →ₗ[F] Pdual p n where
  toFun x := {
    toFun := fun y => ∑ j, ∑ e, ∑ f,
      mpair (x e) (liftM (m.mixL j e f) (m.mixR j e f) (y f))
    map_add' y z := by simp only [Pi.add_apply,map_add, Finset.sum_add_distrib]
    map_smul' b y := by simp only [Pi.smul_apply,map_smul,RingHom.id_apply,smul_eq_mul,
      Finset.mul_sum] }
  map_add' x y := LinearMap.ext fun z => by
    simp only [LinearMap.coe_mk,AddHom.coe_mk,LinearMap.add_apply,
      Pi.add_apply,mpair_add, Finset.sum_add_distrib]
  map_smul' b x := LinearMap.ext fun z => by
    simp only [LinearMap.coe_mk,AddHom.coe_mk,LinearMap.smul_apply,RingHom.id_apply,
      Pi.smul_apply,mpair_smul,smul_eq_mul, Finset.mul_sum]

def Tmix (m : Mixer p n) := B1 m + LinearMap.flip (B1 m)

def Tsym (m : Mixer p n) := T0 p n + Tmix m

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

open scoped BigOperators

namespace HadwigerCounterexample

abbrev Wgt (α : Type*) := α → ℝ

variable {α β : Type*}

/-- Real indicator. -/
def ind (p : Prop) : ℝ := @ite ℝ p (Classical.propDecidable _) 1 0

/-- Total weight. -/
def tot [Fintype α] (w : Wgt α) : ℝ := ∑ x, w x

/-- Weighted average (not normalized if the weights are not a probability law). -/
def avg [Fintype α] (w f : Wgt α) : ℝ := ∑ x, w x * f x

/-- Weight of an event. -/
def pr [Fintype α] (w : Wgt α) (p : α → Prop) := avg w (fun x => ind (p x))

structure IsLaw [Fintype α] (w : Wgt α) : Prop where
  nz (x : α) : 0 ≤ w x
  total : tot w = 1

section Basic

variable [Fintype α] {w v f g : Wgt α} {p q : α → Prop}

end Basic

/-- Restrict weights; * not* renormalized. -/
def subW (w : Wgt α) (p : α → Prop) := fun x => w x * ind (p x)

/-- Divide a finite weight function by its total, giving zero if total is zero. -/
def normW [Fintype α] (w : Wgt α) := fun x => w x / tot w

def unif [Fintype α] : Wgt α := normW fun _ => 1

def unifOn [Fintype α] (p : α → Prop) : Wgt α := normW (fun x => ind (p x))

section Restrict

variable [Fintype α] {w : Wgt α} {p : α → Prop}

end Restrict

def mapW [Fintype α] (w : Wgt α) (f : α → β) : Wgt β := fun y => pr w (fun x => f x = y)

section Prod

variable [Fintype α] [Fintype β] {w : Wgt α} {v : Wgt β}

end Prod

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

open scoped BigOperators

namespace HadwigerCounterexample

variable {ι κ α : Type*}

variable {β : ι → Type*}

def prodW [Fintype ι] (w : ∀ i, Wgt (β i)) : Wgt (∀ i, β i) := fun x => ∏ i, w i (x i)

section

variable [Fintype ι] [DecidableEq ι] [∀ i, Fintype (β i)]

end

section

variable [Fintype ι] [Fintype κ] [Fintype α] [DecidableEq κ]

end

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

variable {A B : Type*} [Fintype A]

def onW (w : Wgt A) (p : A → Prop) := normW (subW w p)

variable [Fintype B]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Real

open scoped Topology

def bp (x : ℝ) := (2:ℝ)^x

variable {ι : Type*} {l : Filter ι} {n f g : ι → ℝ}

namespace ExpSmall

end ExpSmall

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Function LinearMap

variable {I J U : Type} [Fintype I] [Fintype J] [Fintype U]

variable [DecidableEq U] [DecidableEq I] [DecidableEq J]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

variable {A B I : Type} [Fintype A] [Fintype B]

variable [Fintype I] [DecidableEq I]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

instance rowDecidableEq (p : Shape) (n : ℕ) : DecidableEq (Row p n) := inferInstance

abbrev Place (p : Shape) := Comp p.g × Bool

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

variable {p : Shape} {n : ℕ}

def totalRank (x : Profile p n) : ℕ := ∑ i, (x i).rank

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Submodule Module

open scoped BigOperators

variable {I J K L : Type} [Fintype I] [Fintype J] [Fintype K] [Fintype L]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule Module LinearMap

open scoped BigOperators Kronecker

noncomputable section

variable {S T S' T' : Type} [Fintype S] [Fintype T] [Fintype S'] [Fintype T']

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule Module LinearMap

open scoped BigOperators Kronecker

noncomputable section

variable {S T I S' T' : Type} [Fintype S] [Fintype T] [Fintype I]
  [Fintype S'] [Fintype T']

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Finset

variable {I : Type} [Fintype I]

variable {p : Shape} {n N : ℕ}

/-- One side of the lists, with actual point inputs, indexed by the
simultaneous (both units') list positions. Tags passed separately
because matched across the two sides. -/
structure Volley (p : Shape) (n : ℕ) (I : Type) where
  obj : I → Bool
  sel : I → Label p.b
  par : I → Base p.g n

abbrev Tagging (p : Shape) (I : Type) := I → Tag p.g

namespace Volley

variable (v : Volley p n I)

def rayAt (i) := point p (v.sel i) (v.par i)

end Volley

namespace Volley

variable (v : Volley p n I)

end Volley

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I]

namespace Volley

variable (v w : Volley p n I)

end Volley

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Submodule

variable {I : Type} [Fintype I]

variable {p : Shape} {n : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule Module LinearMap

open scoped BigOperators

noncomputable section

variable {p : Shape} {n : ℕ} {I : Type} [Fintype I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Submodule Module

open scoped BigOperators

variable {p : Shape} {N : ℕ}

variable {I J : Type} [Fintype I] [Fintype J]

variable [DecidableEq I] [DecidableEq J]

abbrev Cov (p : Shape) (N : ℕ) := Place p → Space (Vec (Fin N))

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Finset

variable {A I : Type} [Fintype A] [Fintype I] [DecidableEq I]

def draws (I : Type) [Fintype I] (w : Wgt A) : Wgt (I→ A) := prodW (fun _ : I => w)

variable {p : Shape} {N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Finset Function

open scoped BigOperators

variable {g r n b : ℕ} {p : Shape}

abbrev Flavor (_g : ℕ) := Option Unit

namespace Flavor

abbrev full {g : ℕ} : Flavor g := none

def keeps (f : Flavor g) (x : Tag g) (y : Block g) : Prop :=
  match f,y with
  | none, .inl (i,_) => allowed i x
  | some _,.inl _ => False
  | _, .inr _ => True

instance (f : Flavor g) (x : Tag g) (y : Block g) : Decidable (keeps f x y) :=
  Classical.propDecidable _

end Flavor

abbrev Knobs (g n : ℕ) := Block g → Vec (Fin n)

def lit (f : Flavor g) (x : Tag g) (y : Knobs g n) : Base g n :=
  fun i => if f.keeps x i.1 then y i.1 i.2 else 0

def useAtom (p : Shape) {n : ℕ} (x : Tag p.g) (s : Label p.b) (f : Flavor p.g)
    (y : Knobs p.g n) := atom p x s (lit f x y)

abbrev ProbeIdx (g : ℕ) := (Tag g × Tag g)⊕Unit

abbrev Digest (g : ℕ) := Vec (ProbeIdx g)

def asBlock (i : ProbeIdx g) : Block g := i.elim (fun q => Block.O q.1 q.2) (fun _ => Block.S)

def zget (y : Vec (Fin n)) (i : ℕ) := if h:i< n then y ⟨i,h⟩ else 0

def tested (r : ℕ) (y : Vec (Fin n)) :=
  ∑ i : Fin r,zget y (2* i.val)* zget y (2* i.val+1)

def scan (p : Shape) {n} (l : Tag p.g) (f : Flavor p.g) (x : Knobs p.g n) :
    Digest p.g :=
  fun i => if Flavor.keeps f l (asBlock i) then tested p.r (x (asBlock i)) else 0

namespace Digest

variable (q : Digest g)

def feasible (l : Tag g) (f : Flavor g) := ∀ i,¬ Flavor.keeps f l (asBlock i) → q i=0

def diagO := ∑ d : Tag g, ∑ t,q (.inl (d,t))

def sumBit := q.diagO+q (.inr ())

end Digest

def dialed (p : Shape) {n} (l : Tag p.g) (f : Flavor p.g) (x : Knobs p.g n) :=
  (scan p l f x).sumBit

def spins (p : Shape) (n : ℕ) : Wgt (Knobs p.g n) := draws (Block p.g) unif

/-- Projection notation for conditioning on a specified (possible)
diagnostic or diagonal only. -/
def scopedBit (p : Shape) (n : ℕ) (l : Tag p.g) (f : Flavor p.g) (q : F) :
    Wgt (Knobs p.g n) := onW (spins p n) (fun x => dialed p l f x=q)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Finset Function

open scoped BigOperators

variable {A B : Type} [Fintype A] [Fintype B]

variable {I J U : Type} [Fintype I] [Fintype J] [Fintype U]

variable [DecidableEq I] [DecidableEq J] [DecidableEq U]

variable {p : Shape} {n N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Finset

open scoped BigOperators

variable {p : Shape} {n : ℕ} {I J : Type} [Fintype I] [Fintype J]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

variable {A B V W : Type} [Fintype A] [Fintype B]

variable [AddCommGroup V] [Module F V] [AddCommGroup W] [Module F W] [Fintype V] [Fintype W]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap

open scoped BigOperators

variable {I J K : Type} [Fintype I] [Fintype J] [Fintype K]
    [DecidableEq I] [DecidableEq J] [DecidableEq K]

variable (p : Shape)

def profileA (K : ℕ) := 10*(K+1)* psize p*(p.g* p.g+5)

open Filter

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Finset

open scoped BigOperators

variable {p : Shape} {n N : ℕ} {J K : Type} [Fintype J] [Fintype K]

abbrev Party := Vec Bool

variable [DecidableEq J] [DecidableEq K]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Finset Function

open scoped BigOperators

variable {p : Shape} {r n N : ℕ}

variable {q t : Place p→ ℕ} {S : Cov p N}

variable {I J : Type} [Fintype I] [Fintype J]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

variable {p : Shape} {n N r : ℕ} {T : Cov p N}

namespace Bazaar

end Bazaar

namespace Bazaar

end Bazaar

variable {A B V : Type} [Fintype A] [Fintype B] [Fintype V]

variable [AddCommGroup V] [Module F V]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Finset

open scoped BigOperators

variable {p : Shape} {n N : ℕ} {A : Type} [Fintype A]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

variable {p : Shape} {n N r : ℕ}

variable {A : Type} [Fintype A]

namespace Bazaar

variable {T : Cov p N}

end Bazaar

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Finset Function

open scoped BigOperators

variable {p : Shape} {r n : ℕ} {A I : Type} [Fintype A] [Fintype I]

variable [DecidableEq I]

def scanPrice (p : Shape) : ℝ := (1/4)^Fintype.card (ProbeIdx p.g)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Finset Function

open scoped BigOperators

variable {I J G A B : Type} [Fintype I] [Fintype J] [Fintype A] [Fintype B]

variable {p : Shape} {n N : ℕ}

abbrev PlusRack (I : Type) (N : ℕ) := Mat (Fin N) I

abbrev Rack (I : Type) (N : ℕ) := PlusRack I N × PlusRack I N

abbrev Route (I G : Type) := I → G

abbrev Port {I G : Type} (f : Route I G) (g : G) := {i:I//f i=g}

variable [Fintype G]

variable [DecidableEq I] [DecidableEq J] [DecidableEq G]

variable {f : Route I G}

abbrev GeoM (f : Route I G) := ∀ i,Mat (Port f i) (Port f i)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module Finset Filter

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

variable {I A B : Type} [Fintype I] [Fintype A] [Fintype B]

namespace Volley

end Volley

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Module LinearMap Function

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I] [DecidableEq I]

structure Template (p : Shape) (I : Type) where
  aim : I→ Bool
  t : Tagging p I
  s : I→ Label p.b
  f : I→ Flavor p.g

abbrev Inputs (p : Shape) (n : ℕ) (I : Type) := I → Knobs p.g n

namespace Template

variable (v : Template p I)

def draw (y : Inputs p n I) : Volley p n I where
  obj := v.aim
  sel := v.s
  par i := lit (v.f i) (v.t i) (y i)

def state (q : I→ F) (n : ℕ) : Wgt (Inputs p n I) :=
  prodW (fun i : I => scopedBit p n (v.t i) (v.f i) (q i))

end Template

abbrev KeySlots (p : Shape) (t : Tagging p I) := Σ i, TagStar (t i)

instance keySlotsFintype (t : Tagging p I) : Fintype (KeySlots p t) := by
  classical
  infer_instance

def ownPort (t : Tagging p I) : Route (KeySlots p t) (Comp p.g) := fun x => x.2.val

def ownMap (t : Tagging p I) (q : I→ F) : GeoM (ownPort (p:=p) t) :=
  fun _ => Matrix.diagonal (fun i => q i.val.1)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Module LinearMap Submodule Finset Function

variable {p : Shape} {n N : ℕ}

variable {I J K A B : Type} [Fintype I] [Fintype J] [Fintype K]

variable [DecidableEq I] [DecidableEq J] [DecidableEq K]

def layerPhase (M : Mat I J) (N : ℕ) :
    PlusRack I N →ₗ[F] (PlusRack J N →ₗ[F] F) where
  toFun X := mpair (X* M)
  map_add' X Y := LinearMap.ext fun Z => by rw [Matrix.add_mul,mpair_add,LinearMap.add_apply]
  map_smul' a X := LinearMap.ext fun Z => by rw [Matrix.smul_mul,mpair_smul,LinearMap.smul_apply]; rfl

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Function Finset

open scoped BigOperators

variable {I J : Type} [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]
  {N : ℕ}

abbrev Rail (I : Type) := Finset (I × I)

variable {E : Rail I}

def withinRail (M : Mat I I) (E : Rail I) :=
  ∀ i j, (i,j)∉ E→ M i j=0

def crowded (g : Route I J) : Rail I := Finset.univ.filter (fun x => g x.1=g x.2)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix LinearMap Module Submodule Function Finset

variable {p : Shape} {n N : ℕ}

variable {I J G : Type} [Fintype I] [Fintype J] [Fintype G]

variable [DecidableEq I] [DecidableEq J] [DecidableEq G]

instance knFin (g n : ℕ) : Fintype (Knobs g n) := inferInstanceAs (Fintype (Knobs g n))

variable {g : Route I G}

namespace Template

variable (v : Template p I)

end Template

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix

open scoped BigOperators

variable {p : Shape} {n : ℕ}

abbrev MIdx (p : Shape) := Fin p.J × Comp p.g × Comp p.g

abbrev MOne (p : Shape) := (MIdx p × Bool)

def orderedM (m : Mixer p n) (i : MOne p) : Moment p n :=
  if i.2 then m.mixL i.1.1 i.1.2.1 i.1.2.2 else m.mixR i.1.1 i.1.2.1 i.1.2.2

def eitherM (b : Bool) {I : Type} (A : Mat I I) := if b then A else Aᵀ

def selfSum (m : Mixer p n) (f : Vec Bool) :=
  ∑ i : Bool,f i • eitherM i (selfM p n m.mixM)

def blockRank (d : Block p.g) (s t : Label p.b) (A : Moment p n) :=
  (pullM (blockRay p n s d) (blockRay p n t d) A).rank

/-- Matrix on a point's v coordinates for Tmix(x,atom_l). -/
def qmix (m : Mixer p n) (x : Profile p n) (l : Tag p.g) : Moment p n :=
  ∑ j : Fin p.J, ∑ f : TagStar l, ∑ e : Comp p.g,
    (liftM (m.mixL j e f.val)ᵀ (m.mixR j e f.val)ᵀ (x e) +
      liftM (m.mixL j f.val e) (m.mixR j f.val e) (x e))

def unaryGood (m : Mixer p n) (K s0 : ℕ) :=
  ∀ (x : Profile p n) (l : Tag p.g) (s : Label p.b), totalRank x ≤ K → totalRank x > 0 →
    2*(p.J-s0) ≤ blockRank Block.Z s s (qmix m x l + (qmix m x l)ᵀ)

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Module Function

open scoped BigOperators

variable {I J A : Type} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J] [Fintype A]

def prism (B : J → Type) [∀ i,Fintype (B i)] [∀ i,DecidableEq (B i)] :
    Wgt (∀ i,Vec (B i)) := prodW (fun _ : J => unif)

def wavelength (B : J → Type) [∀ i,Fintype (B i)] [∀ i,DecidableEq (B i)] :=
  prism B 0

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Finset

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I]

/-- within-endpoint L/R bit tests. Read only a x=a y, x≠y.
(tests between ordered points; no double counting since L,R and
both orientations are in the mixer hypothesis). -/
abbrev Script (p : Shape) (I : Type) := I → I → Vec (MOne p)

namespace Volley

variable (v : Volley p n I)

def reads (s : Script p I) (m : Mixer p n) :=
  ∀ x y : I,x≠y → v.obj x=v.obj y →
    ∀ i : MOne p, s x y i = evmat (orderedM m i) (v.rayAt x) (v.rayAt y)

end Volley

namespace Volley

variable {v : Volley p n I}

end Volley

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Function LinearMap

open scoped BigOperators

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I] [DecidableEq I]

namespace Template

variable (v : Template p I)

abbrev SameDuet (v : Template p I) :=
  {i : I×I//v.aim i.1=v.aim i.2 ∧ Fintype.equivFin I i.1< Fintype.equivFin I i.2}

abbrev OppDuet (v : Template p I) := {i:I×I//v.aim i.1=true∧v.aim i.2=false}

abbrev Chorus (v : Template p I) := v.SameDuet ⊕ v.OppDuet

instance : Fintype v.SameDuet := inferInstance

instance : Fintype v.OppDuet := inferInstance

/-- Self-Gram bits are tested only when the tags share a component. -/
def sharesComponent (p : Shape) (l d : Tag p.g) :=
  ∃ e : Comp p.g, inc e l ∧ inc e d

instance (p : Shape) (l d : Tag p.g) : Decidable (sharesComponent p l d) :=
  inferInstanceAs (Decidable (∃ e : Comp p.g, inc e l ∧ inc e d))

end Template

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Matrix Finset Filter Function LinearMap

variable {p : Shape} {n N : ℕ}

namespace Template

abbrev Solo (p : Shape) := Template p Unit

variable (v : Solo p)

end Template

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Real

open scoped BigOperators

variable {A B C : Type} [Fintype A] [Fintype B] [Fintype C]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Finset Filter Function

open scoped BigOperators

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I] [DecidableEq I]

def glintRate (K : ℕ) := bp (-((K^2:ℕ):ℝ)-3)

namespace Template

variable (v : Solo p)

end Template

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Module LinearMap Function Filter

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

namespace Template

variable (v : Solo p)

variable {K s : ℕ}

def basebeta (p : Shape) (K : ℕ) :=
  bp (-((K^2:ℕ):ℝ)-1)* scanPrice p

end Template

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Function Finset Submodule

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {V Q A B T : Type} [AddCommGroup V] [Module F V]

variable {p : Shape} {N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Submodule Finset Function Module

open scoped BigOperators

namespace StatusAnalysis

abbrev Nodes := Bool

abbrev Grid := Nodes × Nodes

abbrev Cell (d : ℕ) := Vec (Fin d)

abbrev Par (d : ℕ) := F × Cell d

abbrev Whole (d : ℕ) := Par d × F

abbrev Signal (d e : ℕ) := F × Whole d × Whole e

variable {d e : ℕ}

abbrev Rates := Nodes→ ℕ

abbrev Suite (A B : Rates) (i : Grid) := Signal (A i.1) (B i.2)

variable {A B : Rates}

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Module LinearMap Submodule Function

open scoped BigOperators

namespace StatusAnalysis

variable {A B : Rates} {d e : ℕ}

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Function LinearMap Submodule Module

open scoped BigOperators

namespace StatusAnalysis

variable {L I X Y : Type} [DecidableEq L] [DecidableEq I] [AddCommGroup X]
    [Module F X] [AddCommGroup Y] [Module F Y]

structure Club (I X L : Type) where
  valid : I→ Prop
  writes : I→ X
  addr : I→ Bool→ L

variable (C : Club I X L)

namespace Club

end Club

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Submodule Function Finset

open scoped BigOperators

namespace StatusAnalysis

variable {I L : Type} [DecidableEq L] [DecidableEq I] {d e : ℕ}

open Club

variable {I : Grid → Type} [∀ i,DecidableEq (I i)] {A B : Rates}

abbrev Congress (I : Grid→ Type) (A B : Rates) (L : Type) := ∀ i,Club (I i) (Suite A B i) L

namespace Guild

variable (C : Congress I A B L)

end Guild

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Function Module LinearMap Submodule

open scoped BigOperators

namespace StatusAnalysis

abbrev Ax (p : Shape) (n : ℕ) (d : ℕ) := Cell d→ₗ[F] Profile p n

abbrev Charts (p : Shape) (n : ℕ) (d : Rates) := ∀ i, Ax p n (d i)

variable {p : Shape} {n N : ℕ} {d e : Rates}

abbrev Format := Grid→ ℕ

abbrev Messenger (q : Format) := Σ i:Grid,Fin (q i)

def sendId (b : Bool) (i : Grid) := if b then i.1 else i.2

def parcel (b : Bool) {q : Format} (x : Messenger q) := sendId b x.1

def manager {q : Format} (b : Bool) (t : Tagging p (Messenger q)) (s : Messenger q→ Label p.b)
    (f : Messenger q→ Flavor p.g) : Template p (Messenger q) := ⟨parcel b,t,s,f⟩

def roll {u : ℕ} (f : Ax p n u) (g : Pdual p n) : Cell u := fun i=> g (f (Pi.single i 1))

abbrev Magazine (p : Shape) (d : ℕ) := Digest p.g × Whole d

variable {q : Format}

abbrev Amounts (p : Shape) (q : Format) (d : Rates) (b : Bool) :=
    ∀ i:Messenger q,Magazine p (d (parcel b i))

variable {H : Type} [AddCommMonoid H]

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Submodule Finset Function

open scoped BigOperators

namespace StatusAnalysis

variable {d e : Rates} {p : Shape} {n N : ℕ} {q : Format}

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Function LinearMap Module Submodule

open scoped BigOperators

namespace StatusAnalysis

variable {p : Shape} {n N : ℕ} {q : Format} {d e : Rates}

def owing (p : Shape) {q : Format} {d : Rates}
    (b : Bool) (a : Amounts p q d b) (u : Messenger q→ F) :=
  ∀ i,(a i).1.sumBit=u i

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Module LinearMap Function Submodule

open scoped BigOperators

namespace StatusAnalysis

variable {p : Shape} {n N : ℕ} {q : Format} {d e : Rates}

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

variable {p : Shape} {n N r : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators

open Finset

variable {A : Type} [Fintype A]

abbrev Tiles (A : Type) := Finset (Finset A)

variable {w : Wgt A} {T : Tiles A}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Real Finset

open scoped Topology

variable {A B : Type} {l : Filter A} {U : Ultrafilter A} {x y z v a : A → ℝ}

namespace warm

end warm

namespace ExpSmall

end ExpSmall

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open scoped BigOperators Topology

open Filter

variable {p : Shape} {n N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

variable {A B : Type}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset Filter

open scoped BigOperators Topology

variable {p : Shape} {n N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

variable {p : Shape} {n N : ℕ} {A B V : Type} [Fintype A] [Fintype B]

variable [AddCommGroup V] [Module F V] [FiniteDimensional F V]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module Finset

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Matrix Finset

open scoped BigOperators Topology

inductive PredictionClass
| dusk
| dawn (i : Bool)
| twinned
| noon
deriving Inhabited, DecidableEq

variable {p : Shape}

namespace PredictionClass

end PredictionClass

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Finset LinearMap

open scoped BigOperators

variable {p : Shape} {n N : ℕ}

namespace PredictionClass

end PredictionClass

open PredictionClass

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Finset LinearMap

open scoped BigOperators

noncomputable section

variable {p : Shape} {n : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module Function Finset

open scoped BigOperators

variable {p : Shape} {n : ℕ}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Finset

open scoped BigOperators Topology

open PredictionClass

structure PreparationParameters where
  D : ℕ
  L : ℝ
  d : ℕ
  e : ℕ
  s : ℕ
  u : ℕ
  k : ℕ
  ζ : ℝ
  B : ℕ

namespace PreparationParameters

variable {p : Shape} {M n N : ℕ}

abbrev cycleM (p : Shape) := ∀ n,Mixer p n

end PreparationParameters

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample

noncomputable section

variable {α : Type*} [Fintype α]

end

end Lax793645.ConstructionData.Binary.HadwigerCounterexample

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Real Finset Matrix Function

open scoped BigOperators

variable {p : Shape} {M n N : ℕ}

variable {I J K G : Type} [Fintype I] [Fintype J] [Fintype K] [Fintype G]

variable [DecidableEq I] [DecidableEq J] [DecidableEq K] [DecidableEq G]

namespace Template

variable (v : Template p I) (z : Template p J)

instance inpFinite (p : Shape) (I : Type) [Fintype I] [DecidableEq I] (n : ℕ) :
    Fintype (Inputs p n I) := inferInstanceAs (Fintype (I→ Knobs p.g n))

end Template

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Real

open scoped BigOperators

variable {A B C X Y : Type} [Fintype A] [Fintype B] [Fintype C] [Fintype X] [Fintype Y]

variable {w : Wgt X}

variable {μ : Wgt A}

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Real Function

open scoped BigOperators

variable {A B C K : Type} [Fintype A] [Fintype B] [Fintype C]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Module LinearMap Finset Submodule Function

open scoped BigOperators

namespace StatusAnalysis

variable {p : Shape} {n N K : ℕ}

structure Quill (p : Shape) (q : Format) (d : Rates) (b : Bool) where
  sel : Messenger q → Label p.b
  flav : Messenger q → Flavor p.g
  amp : Amounts p q d b
  script : Script p (Messenger q)

structure Typus (p : Shape) (q : Format) (d e : Rates) where
  t : Tagging p (Messenger q)
  z : Messenger q → F
  qA : Quill p q d true
  qB : Quill p q e false

variable {q : Format} {d e : Rates}

namespace Quill

variable {b : Bool} (w : Quill p q d b) (t : Tagging p (Messenger q)) (z : Messenger q→ F)

def pen := manager b t w.sel w.flav

def moral :=
    Injective w.sel ∧ owing p b w.amp z ∧ ∀ i, (w.amp i).1.feasible (t i) (w.flav i)

end Quill

namespace Typus

variable (w : Typus p q d e)

end Typus

namespace Station

variable (w : Typus p q d e)

end Station

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Finset Matrix Function

open scoped BigOperators Topology

variable {A B C H : Type} [Fintype A] [Fintype B] [Fintype C] [Fintype H]

variable {p : Shape} {n N K M r : ℕ}

namespace StatusAnalysis

structure Appearance (p : Shape) where
  l : Tag p.g
  s : Label p.b
  f : Flavor p.g
  q : F

namespace Appearance

variable (x : Appearance p)

variable {d : ℕ}

end Appearance

namespace Appearance

variable {d : ℕ}

end Appearance

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Finset Matrix Function

open scoped BigOperators Topology

variable {p:Shape} {n N K r d : ℕ}

namespace StatusAnalysis

open Template

namespace Appearance

def nearly (p: Shape) (z: Digest p.g) (u: Par d) (x: Magazine p d) :=
  x.1=z∧ x.2.1=u

end Appearance

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Finset Matrix Function

open scoped BigOperators Topology

open Template

variable {p : Shape} {n N K M r : ℕ}

namespace StatusAnalysis

variable {q:Format} {d : Rates} {b:Bool}

namespace Quill

variable (w : Quill p q d b) (t : Tagging p (Messenger q)) (z : Messenger q → F)

variable (m : Mixer p n)

end Quill

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix LinearMap Module Filter Function

open scoped BigOperators

variable {A B I : Type} [Fintype A] [Fintype B] [Fintype I]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Real Function

open scoped BigOperators

variable {A B I J : Type} [Fintype A] [Fintype B] [Fintype I] [Fintype J]

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Function

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {A B C J : Type} [Fintype A] [Fintype B] [Fintype C] [Fintype J]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Function

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {O X Y B : Type} [Fintype O] [Fintype X] [Fintype Y] [Fintype B]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I J : Type} [Fintype I] [Fintype J] [DecidableEq I] [DecidableEq J]

variable {N : ℕ}

abbrev KeyCoordinates (I : Type) (N : ℕ) := Vec (Fin N×(Bool×I))

def keyPlus : KeyCoordinates I N→ₗ[F] PlusRack I N where
  toFun x u i := x (u,(false,i))
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

def keyMinus : KeyCoordinates I N→ₗ[F] PlusRack I N where
  toFun x u i := x (u,(true,i))
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

def gramPrimitive (M : Mat I I) (x : KeyCoordinates I N) : F :=
  layerPhase M N (keyPlus x) (keyMinus x)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I J A : Type} [Fintype I] [Fintype J] [Fintype A]
  [DecidableEq I] [DecidableEq J] [DecidableEq A] {N : ℕ}

/-- Ambient coordinate order used by the Fourier lemmas. -/
def rackCoordinates (I : Type) (N : ℕ) : KeyCoordinates I N≃ₗ[F] Rack I N where
  toFun x := (keyPlus x,keyMinus x)
  invFun x v := if v.2.1 then x.2 v.1 v.2.2 else x.1 v.1 v.2.2
  left_inv x := by funext v; rcases v with ⟨u,b,i⟩; cases b <;> rfl
  right_inv x := rfl
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I] {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Finset Matrix Function Filter

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ} {q : Format} {d : Rates} {b : Bool}

abbrev NominalAmounts (p : Shape) (q : Format) (d : Rates) (b : Bool) :=
  ∀ i:Messenger q,Digest p.g×Par (d (parcel b i))

def nominalPrinted (b : Bool) (v : Charts p n d) (t : Tagging p (Messenger q))
    (s : Messenger q→ Label p.b) (f : Messenger q→ Flavor p.g) (m : Mixer p n)
    (x : Inputs p n (Messenger q)) : NominalAmounts p q d b :=
  fun i=>(scan p (t i) (f i) (x i),
    role p n (useAtom p (t i) (s i) (f i) (x i)),
    roll (v (parcel b i)) (Tsym m (useAtom p (t i) (s i) (f i) (x i))))

def joinPrinted (a : NominalAmounts p q d b) (r : Messenger q→ F) : Amounts p q d b :=
  fun i=>(a i|>.1,a i|>.2,r i)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Finset Matrix LinearMap Function

open scoped BigOperators Topology

open Template

variable {p:Shape} {M n N K r s0:ℕ}

namespace StatusAnalysis

namespace Quill

variable {q:Format} {d:Rates} {b:Bool} (w:Quill p q d b) (t : Tagging p (Messenger q))
    (z:Messenger q→ F) (m:Mixer p n)

def prelim (K:ℕ) (s:Charts p n d) (i:Messenger q) :=
   d (parcel b i)≤ K^2 ∧ Injective (s (parcel b i)) ∧
   ∀ x,totalRank (s (parcel b i) x)≤ K

def sameInk (i:Messenger q) (v: Magazine p (d (parcel b i))) :=
  Appearance.nearly p (w.amp i).1 (w.amp i).2.1 v

end Quill

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Function Module LinearMap

open scoped BigOperators

variable {p:Shape} {n N M K s0:ℕ}

namespace StatusAnalysis

variable {q:Format} {d e: Rates} {b:Bool}

namespace Fabric

end Fabric

variable {i j:Bool} {L:ℕ}

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Matrix Finset Function LinearMap Module

open scoped BigOperators Topology

open Template

variable {p : Shape} {N n r K : ℕ}

namespace StatusAnalysis

namespace Zodiac

end Zodiac

abbrev Terrain (p:Shape) (r:ℕ):= Tag p.g → F → Wgt (Fin r)

abbrev Gazette (p:Shape) (r:ℕ) (d : Rates) :=
   (i:Nodes)→ Appearance p → Fin r→ Wgt (Magazine p (d i))

variable {d e : Rates}

namespace DualAnalysis

variable (u:Terrain p r) (s:Gazette p r d) (t:Gazette p r e)
  (η:ℝ)

variable {β δ:ℝ}

end DualAnalysis

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Matrix Finset Function Submodule LinearMap

open scoped BigOperators Topology

open Template

variable {p:Shape} {N n r K : ℕ}

namespace StatusAnalysis

namespace DualAnalysis

open Club Guild

variable {d e : Rates}
    {u:Terrain p r} {s:Gazette p r d} {t:Gazette p r e}
    {β η δ:ℝ}

end DualAnalysis

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Club Guild Finset Function

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {r : ℕ} {d e : Rates}

variable {u : Terrain p r} {s : Gazette p r d} {t : Gazette p r e}

variable {β δ η : ℝ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Finset Matrix Filter Function Submodule Module LinearMap

open scoped BigOperators

variable {A B J H : Type} [Fintype A] [Fintype B] [Fintype J]

namespace StatusAnalysis

namespace DualAnalysis

variable {p:Shape} {d e: Rates} {r K:ℕ}

variable (u:Terrain p r) (s:Gazette p r d) (t:Gazette p r e)

end DualAnalysis

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Club Guild Function Finset

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {r : ℕ} {d e : Rates}

variable {u : Terrain p r} {s : Gazette p r d} {t : Gazette p r e}

variable {β δ η : ℝ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Filter Finset LinearMap Module Function

open scoped BigOperators Topology

open Template

namespace StatusAnalysis

namespace DualAnalysis

variable {p:Shape} {r n N K:ℕ} {d:Rates}

end DualAnalysis

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Function Finset

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 500000

variable {p : Shape} {r : ℕ} {d : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Filter Finset Matrix Module LinearMap

open scoped BigOperators Topology

variable {p:Shape} {r n:ℕ}

namespace StatusAnalysis

namespace DualAnalysis

variable {d e:Rates} {u:Terrain p r} {s:Gazette p r d} {t:Gazette p r e}

open PredictionClass

end DualAnalysis

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Function Finset

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 700000

variable {p : Shape} {r : ℕ} {d e : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Club Guild Function LinearMap Finset Matrix Submodule

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 1000000

variable {p : Shape} {n N r K c R : ℕ} {d e : Rates}

variable {u : Terrain p r} {s : Gazette p r d} {t : Gazette p r e}

variable {β δ η : ℝ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function LinearMap Module Finset

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {V Q A B T : Type} [AddCommGroup V] [Module F V]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

noncomputable section

abbrev QField := ZMod 2

variable {B H : Type} [AddCommGroup B] [Module QField B]
  [AddCommGroup H] [Module QField H]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

noncomputable section

set_option backward.isDefEq.respectTransparency false

open scoped BigOperators

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Matrix

noncomputable section

set_option backward.isDefEq.respectTransparency false

abbrev HyperbolicIdx (h : ℕ) := Fin h⊕Fin h

/-- An ordered matrix representative: its symmetric part is the polar
form, whereas the matrix itself retains the quadratic values. -/
def hyperbolicMatrix (h : ℕ) : Matrix (HyperbolicIdx h) (HyperbolicIdx h) QField :=
  Matrix.fromBlocks 0 1 0 0

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Submodule Module

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] {V : I→ Type}
  [∀ i,AddCommGroup (V i)] [∀ i,Module F (V i)]

variable [∀ i,FiniteDimensional F (V i)]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

abbrev ImagePlan (C I : Type) := C→ Space (Vec I)

def imagePlanRank {C I : Type} [Fintype C] [Fintype I] (P : ImagePlan C I) :=∑ e,dim (P e)

structure ImagePin (C I : Type) (N : ℕ) where
  sp : ImagePlan C I
  target : C→ Mat (Fin N) I

variable {A C I : Type} [Fintype A] [Fintype C] [Fintype I] [DecidableEq I] {N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {A C I : Type} [Fintype A] [Fintype C] [Fintype I] [DecidableEq I] {N : ℕ}

structure ImageClosure (C I : Type) [Fintype C] [Fintype I] (c : ℕ) where
  close : ImagePlan C I→ ImagePlan C I
  extensive : ∀ P,P≤ close P
  idempotent : ∀ P,close (close P)=close P
  growth : ∀ P Q,P≤ Q→ close P=P→
    imagePlanRank (close Q)-imagePlanRank P≤ c*(imagePlanRank Q-imagePlanRank P)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {A C I : Type} [Fintype A] [Fintype C] [Fintype I] [DecidableEq I] {N : ℕ}

abbrev ImageCross (C I : Type) := C→ Mat I I

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Finset

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {A C I : Type} [Fintype A] [Fintype C] [Fintype I] [DecidableEq I] {N c : ℕ}

structure ImageLeafMixture (A C I : Type) [Fintype C] [Fintype I] (N : ℕ) where
  T : Tiles A
  pin : Finset A→ ImagePin C I N

namespace ImageLeafMixture

variable (s : ImageLeafMixture A C I N)

variable {s} {X : A→ C→ Mat (Fin N) I} {cl : ImageClosure C I c}
  {w μ : Wgt A} {D ζ : ℝ} {K : ℕ}

end ImageLeafMixture

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators

noncomputable section

namespace IndependentClub

variable {L I S X Y : Type} [DecidableEq L] [DecidableEq I] [Fintype S]

variable [AddCommGroup X] [Module F X] [AddCommGroup Y] [Module F Y]

variable (C : Club I X L) (U : Bool → Space (Vec S)) (v : Bool → I → Vec S)

end IndependentClub

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators

noncomputable section

namespace IndependentClub

variable {L I S X Y : Type} [DecidableEq L] [DecidableEq I] [Fintype S]

variable [AddCommGroup X] [Module F X] [AddCommGroup Y] [Module F Y]

variable (C : Club I X L) (U : Bool → Space (Vec S)) (v : Bool → I → Vec S)

variable [Module.Finite F X]

end IndependentClub

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {B R V : Type} [AddCommGroup B] [Module QField B]
  [AddCommGroup R] [Module QField R] [AddCommGroup V] [Module QField V]

def quadraticFramesAt (q : QuadraticForm QField V) (C : QuadraticForm QField B→ Prop)
    (P : B→ₗ[QField]V) := Function.Injective P ∧ C (q.comp P)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {B C V R : Type} [AddCommGroup B] [Module QField B]
  [AddCommGroup C] [Module QField C] [AddCommGroup V] [Module QField V]
  [AddCommGroup R] [Module QField R]

/-- The three stored blocks are one primal block and the two channel blocks. -/
abbrev QuadraticFull (B C : Type) := B×(C×C)

def quadraticPrimalIn : B→ₗ[QField]QuadraticFull B C:=LinearMap.inl QField _ _

def quadraticXIn : C→ₗ[QField]QuadraticFull B C:=
  (LinearMap.inr QField _ _).comp (LinearMap.inl QField _ _)

def quadraticYIn : C→ₗ[QField]QuadraticFull B C:=
  (LinearMap.inr QField _ _).comp (LinearMap.inr QField _ _)

/-- Exactly the proposed own-frame conditions: a prescribed quadratic form
on the primal image and polar orthogonality of X to that image. Y is free. -/
def quadraticChannelClass (Q : QuadraticForm QField B)
    (A : QuadraticForm QField (QuadraticFull B C)) : Prop :=
  A.comp quadraticPrimalIn=Q ∧
    ∀ (c : C) (b : B),A.polarBilin (quadraticXIn c) (quadraticPrimalIn b)=0

def quadraticChannelValid (q : QuadraticForm QField V) (Q : QuadraticForm QField B)
    (P : QuadraticFull B C→ₗ[QField]V) :=
  quadraticFramesAt q (quadraticChannelClass Q) P

def quadraticChannelRaw [Fintype (QuadraticFull B C→ₗ[QField]V)]
    (q : QuadraticForm QField V) (Q : QuadraticForm QField B) :
    Wgt (QuadraticFull B C→ₗ[QField]V):=unifOn (quadraticChannelValid q Q)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule Module LinearMap

noncomputable section

variable {I : Type} [Fintype I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I A J : Type} [Fintype I] [Fintype A] [Fintype J]

/-- A single primal map acts on both factors of a moment. -/
def quadraticMomentMap (P : Vec I→ₗ[F]Vec A) : Mat I I→ₗ[F]Mat A A := by
  classical
  exact liftM (LinearMap.toMatrix' P) (LinearMap.toMatrix' P)

/-- The ordered product of two polar channel evaluations. Its matrix is
used only as a representative of a quadratic functional. -/
def quadraticChannelBilin (q : QuadraticForm F (Vec A))
    (X Y : J→ Vec A) : LinearMap.BilinForm F (Vec A) :=
  ∑ j,(q.polarBilin (X j)).smulRight (q.polarBilin (Y j))

def quadraticChannelFunctional (q : QuadraticForm F (Vec A))
    (X Y : J→ Vec A) : Mat A A→ₗ[F]F := by
  classical
  exact mpair (quadraticChannelBilin q X Y).toMatrix'

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ} {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {D B : Type} [Fintype D] [Fintype B] [DecidableEq B]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ} {I : Bool→ Type}
  [∀ i,Fintype (I i)] [∀ i,DecidableEq (I i)]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I] {N : ℕ}

/-- Only symmetric supported Gram characters are fixed. This is precisely
quadratic Gram information, without specifying ordered pairings. -/
def quadraticTraced (E : Rail I) (Z : Mat I I) (x : KeyCoordinates I N) : Prop:=
  ∀ M : Mat I I,Mᵀ=M → withinRail M E → gramPrimitive M x=mpair M Z

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap Module Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I G : Type} [Fintype I] [Fintype G] [DecidableEq I] [DecidableEq G]

def geoMatrix (g : Route I G) (A : GeoM g) : Mat I I:=
  fun i j=> if h:g i=g j then A (g i) ⟨i,rfl⟩ ⟨j,h.symm⟩ else 0

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

/-- N is half the ambient dimension. The primal frame is stored once. -/
abbrev OneFrame (p : Shape) (n N : ℕ) :=
  QuadraticFull (Ray p n) (Vec (Fin p.h))→ₗ[F]Vec (HyperbolicIdx N)

abbrev OneOrient (p : Shape) (n N : ℕ) := Comp p.g→ OneFrame p n N

abbrev OneAmbient (p : Shape) (N : ℕ) :=
  Comp p.g→ Mat (HyperbolicIdx N) (HyperbolicIdx N)

variable {p : Shape} {n N : ℕ}

def oneFrameLaw (m : Mixer p n) (o : OneOrient p n N) : Prop :=
  ∀ e,quadraticChannelValid (hyperbolicMatrix N).toQuadraticForm'
    (selfM p n m.mixM).toQuadraticForm' (o e)

def onePrimal (P : OneFrame p n N) : Ray p n→ₗ[F]Vec (HyperbolicIdx N) :=
  P.comp quadraticPrimalIn

def oneChannelX (P : OneFrame p n N) (j : Fin p.h) :=
  P (quadraticXIn (Pi.single j 1))

def oneChannelY (P : OneFrame p n N) (j : Fin p.h) :=
  P (quadraticYIn (Pi.single j 1))

def oneMomentEmbed (o : OneOrient p n N) : Profile p n→ₗ[F]OneAmbient p N where
  toFun x e:=quadraticMomentMap (onePrimal (o e)) (x e)
  map_add' x y:=by ext e i j; simp only [Pi.add_apply,map_add,Matrix.add_apply]
  map_smul' c x:=by ext e i j; simp only [Pi.smul_apply,map_smul,RingHom.id_apply,
    Matrix.smul_apply]

def oneFunctional (o : OneOrient p n N) : OneAmbient p N→ₗ[F]F where
  toFun x:=∑ e,quadraticChannelFunctional (hyperbolicMatrix N).toQuadraticForm'
    (oneChannelX (o e)) (oneChannelY (o e)) (x e)
  map_add' x y:=by simp only [Pi.add_apply,map_add,Finset.sum_add_distrib]
  map_smul' c x:=by simp only [Pi.smul_apply,map_smul,RingHom.id_apply,
    Finset.smul_sum]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

instance oneFrameFintype (p : Shape) (n N : ℕ) : Fintype (OneFrame p n N) := by
  classical
  letI : Fintype (QuadraticFull (Ray p n) (Vec (Fin p.h))):=inferInstance
  letI : Fintype (Vec (HyperbolicIdx N)):=inferInstance
  exact Fintype.ofInjective (fun f : OneFrame p n N=>⇑f) DFunLike.coe_injective

instance oneOrientFintype (p : Shape) (n N : ℕ) : Fintype (OneOrient p n N) :=
  inferInstanceAs (Fintype (Comp p.g→ OneFrame p n N))

/-- The new raw law samples independent, uniformly distributed single frames
at the cycle components. The own X-channel constraints are part of its support. -/
def oneRaw (m : Mixer p n) (N : ℕ) : Wgt (OneOrient p n N) := by
  classical
  exact prodW (fun _ : Comp p.g=> quadraticChannelRaw (C:=Vec (Fin p.h))
    (hyperbolicMatrix N).toQuadraticForm' (selfM p n m.mixM).toQuadraticForm')

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {A B : Type} [AddCommGroup A] [Module F A] [AddCommGroup B] [Module F B]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

abbrev OneUnit (p : Shape) (n N : ℕ) := Bool→ OneOrient p n N

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I]

abbrev OneKeys (t : Tagging p I) (N : ℕ) := ∀ a,TagStar (t a)→ Vec (HyperbolicIdx N)

def oneVolleyKeys (v : Volley p n I) (t : Tagging p I) (x : OneUnit p n N) : OneKeys t N :=
  fun a e=> onePrimal (x (v.obj a) e.val) (v.rayAt a)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I J : Type} [Fintype I] [Fintype J] {V : J→ Type}
  [∀ j,AddCommGroup (V j)] [∀ j,Module F (V j)] [∀ j,FiniteDimensional F (V j)]

variable {C : Type} [Fintype C]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

abbrev OneBlock := Bool⊕(Bool⊕Bool)

def oneBlockSlots (p : Shape) (n : ℕ) : OneBlock→ Type
  | Sum.inl _=> Row p n
  | Sum.inr _=> Fin p.h

instance oneBlockSlotsFintype (p : Shape) (n : ℕ) (b : OneBlock) : Fintype (oneBlockSlots p n b) := by
  cases b <;> dsimp only [oneBlockSlots] <;> infer_instance

abbrev OneColumn (p : Shape) (n : ℕ) := Σ b : OneBlock,oneBlockSlots p n b

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

def oneUnitRaw (m : Mixer p n) (N : ℕ) : Wgt (OneUnit p n N) :=
  prodW (fun _ : Bool=> oneRaw m N)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix LinearMap Function

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I G : Type} [Fintype I] [Fintype G] [DecidableEq I] [DecidableEq G]
  {p : Shape} {n N : ℕ}

def oneScatter (t : Tagging p I) (N : ℕ) : OneKeys t N ≃ Rack (KeySlots p t) N where
  toFun x:=(fun a i=> x i.1 i.2 (Sum.inl a),fun a i=> x i.1 i.2 (Sum.inr a))
  invFun x:=fun i e a=> Sum.elim (x.1.col ⟨i,e⟩) (x.2.col ⟨i,e⟩) a
  left_inv x:=by funext i e a; cases a <;> rfl
  right_inv x:=by apply Prod.ext <;> rfl

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I T G : Type} [Fintype I] [DecidableEq I] [Fintype T] [DecidableEq T]
  [Fintype G] [DecidableEq G] {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open LinearMap Module Function

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {B R V : Type} [AddCommGroup B] [Module F B]
  [AddCommGroup R] [Module F R] [FiniteDimensional F R]
  [AddCommGroup V] [Module F V] [FiniteDimensional F V]

variable [Fintype V] [Fintype (B→ₗ[F]V)] [Fintype (Module.Dual F R)]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open LinearMap Module Function Finset

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open LinearMap Module Function Finset Submodule

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

abbrev OneAtomKey (l : Tag p.g) (N : ℕ):=TagStar l→ Vec (HyperbolicIdx N)

abbrev OneAugur (p : Shape) (N : ℕ):=∀ l : Tag p.g,F→ OneAtomKey l N→ F

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Function LinearMap Submodule Finset Module

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap Filter Real

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I] {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ} {I : Bool→ Type}
  [∀ i,Fintype (I i)] [∀ i,DecidableEq (I i)]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

abbrev OneCross (p : Shape) (n : ℕ) := ImageCross (Comp p.g) (OneColumn p n)

variable {V : Type} [AddCommGroup V] [Module F V] [Fintype V]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {A B : Type} [AddCommGroup A] [Module F A] [AddCommGroup B] [Module F B]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

variable {I : Type} [Fintype I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ} {I : Type} [Fintype I] [DecidableEq I]

variable {N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ}

variable {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

def oneInner (x : OneUnit p n N) (i : Bool) : Profile p n→ₗ[F]F:=
  (oneFunctional (x (!i))).comp (oneMomentEmbed (x i))

variable {I : Type} [Fintype I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

noncomputable section

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Filter Finset PredictionClass

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {N M : ℕ}

abbrev OneSeason (p : Shape) (M : ℕ):=∀ n,OneAugur p (M* n)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PredictionClass

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

variable {p : Shape} {N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

abbrev SymCover (p : Shape) (N : ℕ) := Comp p.g→ Space (Vec (Fin N))

variable {p : Shape} {r N : ℕ} {S : SymCover p N}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {A : Type} [Fintype A] {p : Shape} {N : ℕ}

variable {n : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ} {T : SymCover p (2* N)}

namespace OneBazaar

end OneBazaar

namespace OneBazaar

end OneBazaar

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

def oneBySide (w : Wgt (OneUnit p n N)) (m : Mixer p n) (H : ℝ) : Prop :=
  ∀ i o,mapW w (fun x=> x i) o≤ H* oneRaw m N o

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Filter Finset

open scoped Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

abbrev OneLeafMixture (p : Shape) (n N : ℕ):=
  ImageLeafMixture (OneUnit p n N) (Comp p.g) (OneColumn p n) (2* N)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ} {T : SymCover p (2* N)}

namespace OneBazaar

end OneBazaar

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ} {T : SymCover p (2* N)}

namespace OneBazaar

end OneBazaar

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ}

namespace OneBazaar

variable {T : SymCover p (2* N)}

end OneBazaar

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Function Finset PredictionClass

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Function Finset PredictionClass

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters PredictionClass Filter Finset

open scoped Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N M : ℕ}

abbrev OneTale (p : Shape) (M : ℕ):=∀ n,Wgt (OneUnit p n (M* n))

abbrev OneRhythms (p : Shape) (M : ℕ):=∀ n,OneLeafMixture p n (M* n)

abbrev OneMarks (p : Shape) (n N : ℕ):=OneUnit p n N→ Bool→ Profile p n

structure OneSketch (p : Shape) (M : ℕ) where
  c : PredictionClass
  α : Party
  r : F
  m : ∀ n,OneMarks p n (M* n)
  L : ∀ n,OneUnit p n (M* n)→ Bool→ Finset (Label p.b)
  g : Bool→ OneSeason p M
  ε : ℕ→ ℝ

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Function

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {n N K:ℕ} {C ζ:ℝ}

variable {pop:OneLeafMixture p n N} {μ:Wgt (OneUnit p n N)} {m:Mixer p n}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Matrix LinearMap Module Submodule Function

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ} {d : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Filter Finset Matrix Function

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ}

abbrev OneSilhouette (p : Shape) (N r : ℕ):=∀ l : Tag p.g,F→ OneAtomKey l N→ Fin r

namespace OneAppearance

variable (x : Appearance p)

variable (Y : OneSilhouette p N r)

variable {d : ℕ}

end OneAppearance

namespace OneAppearance

variable (x : Appearance p) (Y : OneSilhouette p N r)

variable {d : ℕ}

end OneAppearance

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap Module Submodule Filter Real

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N K s : ℕ}

variable (v : Template.Solo p)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Template Finset Matrix Function LinearMap Module Submodule Filter Real

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Template Finset Matrix Function LinearMap Module Submodule Filter Real

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

variable (v : Solo p)

variable {K s : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Filter Finset Matrix Function Template

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N K M r : ℕ}

structure OneUnaryParameters (p : Shape) (M K s : ℕ) : Prop where
  hM : 1≤ M
  hg : Odd p.g
  hJ : 1≤ p.j
  hR : 1≤ p.r
  profiles : 2* profileA p K< s
  gleaming : bp (-((p.J-s:ℕ):ℝ))* bp s< glintRate K

namespace OneAppearance

variable (x : Appearance p) {s0 : ℕ}

end OneAppearance

open OneAppearance

variable {s0 : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Template StatusAnalysis StatusAnalysis.DualAnalysis OneAppearance Filter Finset Matrix Function LinearMap Module

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ} {d : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis OneAppearance Template

open Matrix Filter Finset LinearMap Module Function

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {r n N : ℕ} {d : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Function Finset

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {T : Type} {p : Shape} {N r s K R : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function Filter

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I] {p : Shape} {n N : ℕ}

def oneQueryCoordinateEquiv (t : Tagging p I) (N : ℕ) :
    KeyCoordinates (KeySlots p t) N ≃ OneKeys t N :=
  (rackCoordinates (KeySlots p t) N).toEquiv.trans (oneScatter t N).symm

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function LinearMap

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 200000

variable {I T : Type} [Fintype I] [DecidableEq I] [Fintype T] [DecidableEq T]
  {p : Shape} {n N : ℕ}

/-- The one-frame reference fixes quadratic values and polar pairings
within each component, without fixing ordered products of its halves. -/
def oneOwnPart (t : Tagging p I) (q : I → F)
    (x : KeyCoordinates (KeySlots p t) N) : Prop:=
  quadraticTraced (crowded (ownPort t)) (geoMatrix (ownPort t) (ownMap t q)) x

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Function Finset

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I J : Type} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]
  {p : Shape} {N : ℕ}

def oneOwnKeyPart (t : Tagging p I) (q : I→ F) (x : OneKeys t N):=
  oneOwnPart t q ((oneQueryCoordinateEquiv t N).symm x)

def oneLawNu (p : Shape) (N : ℕ) (t : Tagging p I) (q : I→ F) : Wgt (OneKeys t N):=
  unifOn (oneOwnKeyPart t q)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open LinearMap Module Function Finset

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {N R r s : ℕ} {I T : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function LinearMap Module Finset

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {N r s K R : ℕ} {I T : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Function Finset

open scoped BigOperators Classical

noncomputable section

variable {g : ℕ}

/-- The vertex at the start of an oriented cycle component. -/
def cycleOrigin (e : Comp g) : Tag g :=
  if h : 3≤ g then (CycleGeometry.forwardEquiv h).symm e else e.val.1

def cycleWeight (e f : Comp g) : F :=
  if h : 2≤ g then ∑ i : Fin ((g-1)/2),
    if CycleGeometry.forward h (CycleGeometry.matchingVertex (cycleOrigin e) i)=f then 1 else 0
  else 0

theorem matching_vertex_injective (t : Tag g) :
    Injective (CycleGeometry.matchingVertex t) := by
  intro i j h
  have he:=congrArg Fin.val (add_right_cancel h)
  apply Fin.ext
  dsimp only [CycleGeometry.matchingVertex] at he
  omega

theorem cycle_weight_exists (hg : 3≤ g) (e : Comp g) : ∃ f,cycleWeight e f=1 := by
  let i : Fin ((g-1)/2):=⟨0,by omega⟩
  let f:=CycleGeometry.forward (by omega : 2≤ g) (CycleGeometry.matchingVertex (cycleOrigin e) i)
  refine ⟨f,?_⟩
  simp only [cycleWeight,dif_pos (show 2≤ g by omega)]
  rw [sum_eq_single i]
  · simp [f]
  · intro j _ hji
    rw [if_neg]
    intro h
    exact hji (matching_vertex_injective _ (CycleGeometry.forward_injective hg h))
  simp

/-- One representative suffices to store the matrix for a whole matching. -/
def cycleAnchor (e : Comp g) : Comp g :=
  if hg : 3≤ g then (cycle_weight_exists hg e).choose else e

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Function Finset

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ}

abbrev ReducedIndex (p : Shape):=Fin p.J × Comp p.g

abbrev ReducedOne (p : Shape):=ReducedIndex p × Bool

abbrev ReducedBits (p : Shape):=ReducedOne p × Bool

def reducedSlot (i : ReducedOne p) : MOne p:=
  ((i.1.1,i.1.2,cycleAnchor i.1.2),i.2)

def reducedOrdered (m : Mixer p n) (i : ReducedOne p):=orderedM m (reducedSlot i)

def reducedIndexedSum (m : Mixer p n) (c : Vec (ReducedBits p)):=
  ∑ i,c i •eitherM i.2 (reducedOrdered m i.1)

/-- The expanded storage table contains only one independent L/R pair per
cycle component. It is retained as an adapter to the scalar geometry API. -/
def ReducedMixerLaw (m : Mixer p n) : Prop :=
  3≤ p.g ∧
    (∀ j e f,m.mixL j e f=cycleWeight e f •m.mixL j e (cycleAnchor e)) ∧
    (∀ j e f,m.mixR j e f=m.mixR j e (cycleAnchor e))

def reducedBinaryGood (m : Mixer p n) : Prop :=
  ReducedMixerLaw m ∧ ∀ s t : Label p.b,s≠t→
    ∀ (c : Vec (ReducedBits p)) (b : Vec Bool),c≠0 ∨ b≠0→
      n≤5* blockRank Block.sharp s t (reducedIndexedSum m c+selfSum m b)

/-- Expand one set of independent prescribed bits along the cycle matchings. -/
def reducedScript {I : Type} (s : Script p I) : Script p I:=fun x y i=>
  if i.2 then cycleWeight i.1.2.1 i.1.2.2* s x y ((i.1.1,i.1.2.1,cycleAnchor i.1.2.1),true)
  else s x y ((i.1.1,i.1.2.1,cycleAnchor i.1.2.1),false)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Function Finset Filter

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ} {I : Type} [Fintype I] [DecidableEq I]

abbrev OneCrossing (p : Shape) (l d : Tag p.g):={e : Comp p.g//inc e l ∧inc e d}

abbrev OneHarm (p : Shape) (l d : Tag p.g):=
  ReducedBits p⊕{u : Unit//Template.sharesComponent p l d}

abbrev oneAbbey (v : Template p I) : v.Chorus→ Type
  | .inl i=> OneHarm p (v.t i.val.1) (v.t i.val.2)
  | .inr i=> OneCrossing p (v.t i.val.1) (v.t i.val.2)

instance (v : Template p I) (i : v.Chorus) : Fintype (oneAbbey v i):=
  i.rec (fun _=> inferInstanceAs (Fintype (OneHarm p _ _)))
    (fun _=> inferInstanceAs (Fintype (OneCrossing p _ _)))

instance (v : Template p I) (i : v.Chorus) : DecidableEq (oneAbbey v i):=Classical.typeDecidableEq _

def oneKappa (v : Template p I):=wavelength (oneAbbey v)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I : Type} [Fintype I] [DecidableEq I] {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function Filter

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I A : Type} [Fintype I] [DecidableEq I] [Fintype A] [Nonempty A]
  {p : Shape} {n N : ℕ}

def oneQueryPValues (v : Template p I) (o : OneUnit p n N) (x : Inputs p n I) : I→ F :=
  fun i=> oneInner o (v.aim i) (useAtom p (v.t i) (v.s i) (v.f i) (x i))

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Function Filter

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {I A : Type} [Fintype I] [DecidableEq I] [Fintype A] [Nonempty A]
  {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Finset Matrix Function Filter

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ} {q : Format} {d : Rates} {b : Bool}

/-- The scalar status vocabulary is unchanged; its parity coordinate now
comes from the single quadratic frame and its opposite channels. -/
def onePrinted (b : Bool) (v : Charts p n d) (t : Tagging p (Messenger q))
    (s : Messenger q→ Label p.b) (f : Messenger q→ Flavor p.g) (m : Mixer p n)
    (o : OneUnit p n N) (x : Inputs p n (Messenger q)) : Amounts p q d b :=
  joinPrinted (nominalPrinted b v t s f m x) (oneQueryPValues (manager b t s f) o x)

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Filter Finset Matrix Function

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ} {q : Format} {d : Rates} {b : Bool}

namespace OneQuill

variable (w : Quill p q d b) (t : Tagging p (Messenger q)) (z : Messenger q→ F)
  (o : OneUnit p n N)

variable (m : Mixer p n)

end OneQuill

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function LinearMap Finset StatusAnalysis Filter

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis LinearMap Module Matrix Function Finset

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

variable {p : Shape} {n N d : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function LinearMap Finset StatusAnalysis Filter

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

namespace OneQuill

variable {p : Shape} {n N r : ℕ} {q : Format} {d : Rates} {b : Bool}

variable (w : Quill p q d b) (t : Tagging p (Messenger q)) (z : Messenger q→ F)
  (o : OneUnit p n N) (m : Mixer p n) (s : Charts p n d) (Y : OneSilhouette p N r)

end OneQuill

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Finset Function

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ} {q : Format} {d e : Rates} {b : Bool}

namespace OneQuill

variable (w : Quill p q d b) (t : Tagging p (Messenger q)) (z : Messenger q→ F)
  (μ : Wgt (OneUnit p n N)) (P : OneUnit p n N→ Prop)
  (m : Mixer p n) (s : Charts p n d) (Y : OneSilhouette p N r)

end OneQuill

namespace OneTypus

variable (w : Typus p q d e) (o o' : OneUnit p n N)
  (s : Charts p n d) (t : Charts p n e) (m : Mixer p n) (Y : OneSilhouette p N r)

end OneTypus

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function LinearMap Finset StatusAnalysis Filter

open scoped Classical Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

namespace OneTypus

variable {p : Shape} {n N r : ℕ} {q : Format} {d e : Rates}

variable (w : Typus p q d e) (o o' : OneUnit p n N)
  (s : Charts p n d) (t : Charts p n e) (m : Mixer p n) (Y : OneSilhouette p N r)

end OneTypus

namespace OneTypus

variable {p : Shape} {n N r : ℕ} {q : Format} {d e : Rates}

variable (w : Typus p q d e) (μ ρ : Wgt (OneUnit p n N))
  (F G : OneUnit p n N→ Prop) (s : Charts p n d) (t : Charts p n e)
  (m : Mixer p n) (Y : OneSilhouette p N r) (θ : ℝ)

end OneTypus

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ} {I : Type} [Fintype I] [DecidableEq I]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis

noncomputable section

variable {p : Shape} {q : Format} {d e : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Finset LinearMap Submodule Module Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n : ℕ}

def oneDeckMax (p : Shape) (K : ℕ):=Fintype.card (Comp p.g)*(K+4* p.h)^2

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Submodule Module Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Submodule Module Function Finset

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Finset Matrix Function LinearMap Module Submodule

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

variable {p : Shape} {n N : ℕ} {q : Format} {d e : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

namespace OneOptions

variable {p : Shape} {n N K : ℕ} {q : Format} {d e : Rates} {side : Bool}

end OneOptions

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N K : ℕ}

structure OneStation (p : Shape) (n N K : ℕ) (s : OneLeafMixture p n N) where
  cAxes : s.T→(d : Rates)→ Charts p n d
  mails : s.T→ s.T→ Fin (2^oneDeckMax p K)→ OneCross p n

namespace OneStation

variable {s : OneLeafMixture p n N} (v : OneStation p n N K s)

variable {q:Format} {d e:Rates} (w:Typus p q d e)

end OneStation

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

variable {I A B : Type} [Fintype I] [DecidableEq I] [Fintype A] [Fintype B]

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N K : ℕ} {q : Format} {d e : Rates}

namespace OneStation

variable {pop : OneLeafMixture p n N} (v : OneStation p n N K pop)

end OneStation

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Finset Function

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {n N K r:ℕ} {pop:OneLeafMixture p n N}

namespace OneStation

end OneStation

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis StatusAnalysis.Guild StatusAnalysis.Club

open Matrix LinearMap Submodule Module Finset Function

open scoped BigOperators

noncomputable section

variable {p : Shape} {n N r K : ℕ} {d e : Rates}

variable {u : Terrain p r} {s : Gazette p r d} {t : Gazette p r e} {β η δ : ℝ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Finset Matrix Module LinearMap Submodule Function

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters PredictionClass Filter Finset

open scoped Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N M : ℕ} {q : PreparationParameters}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters PredictionClass Filter Finset

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {l : Filter ℕ} {p : Shape} {M n N : ℕ} {q : PreparationParameters}
  {m : cycleM p} {s : OneRhythms p M} {w : OneTale p M}

variable {b : OneSketch p M}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters PredictionClass Filter Finset Matrix

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ} {q : PreparationParameters}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis OneAppearance Function LinearMap Finset

open StatusAnalysis.DualAnalysis

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N c R : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function LinearMap Finset PreparationParameters

open scoped BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 800000

variable {p : Shape} {n N : ℕ} {q : PreparationParameters}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Function LinearMap Finset

open scoped Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters PredictionClass Filter Finset

open scoped Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N M : ℕ} {q : PreparationParameters} {l : Filter ℕ}
  {m : cycleM p} {w : OneTale p M} {s : OneRhythms p M} {U : Ultrafilter ℕ}
  {b : OneSketch p M}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters StatusAnalysis Filter

open scoped Topology

noncomputable section

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Filter PreparationParameters PredictionClass Finset

open scoped Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N M : ℕ} {q : PreparationParameters}

variable {m : cycleM p} {w : OneTale p M} {l : Filter ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Filter Matrix PreparationParameters

open scoped BigOperators Topology

noncomputable section

namespace OneParameters

end OneParameters

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open Matrix Function Finset Module LinearMap Filter

open scoped BigOperators Topology

open Template

variable {p:Shape} {n N K M r s0:ℕ}

namespace StatusAnalysis

open PreparationParameters Station PredictionClass DualAnalysis Club Guild

variable {b:PreparationParameters}

end StatusAnalysis

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters StatusAnalysis StatusAnalysis.DualAnalysis

open Filter Finset Matrix Function

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {n N K M r s0:ℕ} {q:PreparationParameters}
  {pop:OneLeafMixture p n N} {m:Mixer p n}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.Appearance StatusAnalysis.DualAnalysis OneAppearance Filter Finset Matrix Function LinearMap Module Template

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 1000000

variable {p : Shape} {n N K M r s0 : ℕ} {d : Rates}

namespace OneAppearance

variable (x : Appearance p) (Y : OneSilhouette p N r)

variable {d : ℕ}

end OneAppearance

namespace OneQuill

variable {q : Format} {d : Rates} {b : Bool}

def oneGeneric (w : Quill p q d b) : Prop:=∀ i,w.flav i=Flavor.full

end OneQuill

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Finset Function

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {n N K r:ℕ} {pop:OneLeafMixture p n N}

namespace OneStation

end OneStation

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open PreparationParameters StatusAnalysis Filter Finset Function

open scoped Topology BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 1000000

variable {p:Shape} {M s0:ℕ} {q:PreparationParameters} {l:Filter ℕ}
  {m:cycleM p} {s:OneRhythms p M} {w:OneTale p M}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Function LinearMap

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 600000

variable {p : Shape} {n N c R : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis Club Guild Function LinearMap Finset Matrix Submodule

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

set_option maxHeartbeats 1000000

variable {p : Shape} {n N r K c R : ℕ} {d e : Rates}

variable {u : Terrain p r} {s : Gazette p r d} {t : Gazette p r e}

variable {β δ η : ℝ}

open OneAppearance

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

noncomputable section

open Filter Matrix Module LinearMap Finset Function

open scoped BigOperators Topology

open Template

open StatusAnalysis

namespace OneExactOptions

open PreparationParameters OneStation PredictionClass Club Guild DualAnalysis

variable {p : Shape} {n N M r s0 K coords : ℕ} {w:OneLeafMixture p n N} {b:PreparationParameters}

end OneExactOptions

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Matrix Submodule LinearMap

open scoped BigOperators

noncomputable section

variable {d e : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis PredictionClass

open Finset Matrix Function

open scoped BigOperators

noncomputable section

variable {p : Shape} {n N r : ℕ} {A B : Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis PredictionClass Template

open Finset Matrix Function

open scoped BigOperators

noncomputable section

variable {p : Shape} {N r : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Filter Finset Function

open scoped Classical BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {N r s:ℕ} {I J:Type} [Fintype I] [DecidableEq I] [Fintype J] [DecidableEq J]

structure OnePaint (t:Tagging p I) (N:ℕ) where
  coeff:ℝ
  flies:∀ i,OneAtomKey (p:=p) (t i) N→ Prop

def oneMural {t:Tagging p I} (F:J→ OnePaint t N):Wgt (OneKeys t N):=
  fun x=>∑ j,(F j).coeff*∏ i,ind ((F j).flies i (x i))

def OneDesign (t:Tagging p I) (W:Wgt (OneKeys t N)) (k:ℕ):Prop:=
  ∃ F:Fin k→ OnePaint t N,W=oneMural F ∧ ∀ j,|(F j).coeff|≤1

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis PredictionClass Template Filter

open Finset Matrix Function

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {N r:ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis PredictionClass

open Matrix Finset Function LinearMap Module

open scoped BigOperators Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {n N r:ℕ} {A B:Rates}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis OneAppearance Template Filter Finset Matrix Function

open scoped BigOperators Topology Classical

noncomputable section

set_option backward.isDefEq.respectTransparency false

namespace OneQuill

variable {p:Shape} {q:Format} {d:Rates} {b:Bool} {n N K r:ℕ}

variable (w:Quill p q d b) (t:Tagging p (Messenger q)) (z:Messenger q→ F)

def oneBaseDeposit (m:Mixer p n) (o:OneUnit p n N) (s:Charts p n d)
    (x:Inputs p n (Messenger q)):Prop:=
  (∀ i,w.sameInk i (onePrinted b s t w.sel w.flav m o x i)) ∧
    ((w.pen t).draw x).reads (reducedScript w.script) m ∧
      oneOwnKeyPart t z (oneVolleyKeys ((w.pen t).draw x) t o)

def oneBaseProwl (s:Charts p n d) (m:Mixer p n) (o:OneUnit p n N)
    (W:Wgt (OneKeys t N)):=
  avg ((w.pen t).state z n) (fun x=> ind (oneBaseDeposit w t z m o s x)*
    W (oneVolleyKeys ((w.pen t).draw x) t o))

structure OneBaseSteady (m:Mixer p n) (K:ℕ) (s:Charts p n d)
    (o:OneUnit p n N):Prop where
  frame:∀ i,oneFrameLaw m (o i)
  steadyAxes (i:Messenger q):Quill.prelim (b:=b) K s i
  enough (i:Messenger q):(w.amp i).1.diagO=(w.amp i).2.1.1
  generic:oneGeneric w

def oneDilate (K:ℕ):=oneKappa (w.pen t)*(basebeta p K/2)^Fintype.card (Messenger q)

end OneQuill

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Filter Finset Function

open scoped Classical Topology BigOperators

noncomputable section

set_option backward.isDefEq.respectTransparency false

namespace OneQuill

variable {p:Shape} {q:Format} {d:Rates} {b:Bool} {K s0:ℕ}

def OneBaseSober {n N:ℕ} (w:Quill p q d b) (t:Tagging p (Messenger q))
    (z:Messenger q→ F) (K:ℕ) (H:OneKeys t N→ Prop) (m:Mixer p n) (α:ℝ)
    (o:OneUnit p n N):=
  ∀ s:Charts p n d,OneBaseSteady w m K s o →
    α≤ oneBaseProwl w t z s m o (fun k=> ind (H k))

end OneQuill

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Binary

noncomputable section

namespace HadwigerCounterexample

open HadwigerMatching Real Filter

end HadwigerCounterexample

end

end Lax793645.ConstructionData.Binary

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Filter Finset PreparationParameters

open scoped BigOperators Topology

noncomputable section

set_option backward.isDefEq.respectTransparency false

namespace OneConstruction

variable {p:Shape} {n N M s0:ℕ} {b:PreparationParameters}

open HadwigerMatching

end OneConstruction

end

end Lax793645.ConstructionData.Frames

end

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.Guild Finset Function

noncomputable section

variable {I : Grid → Type} [∀ i,DecidableEq (I i)] {A B : Rates} {b j : ℕ}

end

end Lax793645.ConstructionData.Frames
end

-- Lax793645.BaseQueryHits
section
namespace Lax793645.BaseQueryHits

section

open Lax793645.ConstructionData.Binary

open Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Filter Finset Function

open scoped Classical Topology BigOperators

open Lax793645.ConstructionData.Frames.OneQuill

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {q:Format} {d:Rates} {b:Bool} {K s0:ℕ}

axiom one_base_product_relative_hit (w:Quill p q d b)
    (t:Tagging p (Messenger q)) (z:Messenger q→ F) (hw:w.moral t z)
    (M:ℕ) (h:OneUnaryParameters p M K s0) (hM:4≤ M) (C:ℝ) (k:ℕ)
    (ε:ℝ) (hε:0<ε):
    ∃ c:ℝ,0< c ∧ ∀ᶠ n:ℕ in atTop,let N:=M* n;
      ∀ (m:Mixer p n) (u:Wgt (OneUnit p n N)),IsLaw u →
      oneBySide u m (bp ((1/32:ℝ)* n)) →
      (∀ x,u x≤ bp (C*(2* N))* oneUnitRaw m N x) →
      Fintype.card (Row p n)+2* p.h+3≤ N → unaryGood m K s0 → reducedBinaryGood m →
      ∀ H:OneKeys t N→ Prop,OneDesign t (fun x=> ind (H x)) k →
      ε≤ pr (oneLawNu p N t z) H →
      pr u (fun o=>¬OneBaseSober w t z K H m
        (oneDilate w t K*(pr (oneLawNu p N t z) H/4)) o)≤ bp (-c* n)

end

section

open Lax793645.ConstructionData.Binary

open Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis Filter Finset Function

open scoped Classical Topology BigOperators

open Lax793645.ConstructionData.Frames.OneQuill

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {q:Format} {d:Rates} {b:Bool} {K s0:ℕ}

end

end Lax793645.BaseQueryHits
end
