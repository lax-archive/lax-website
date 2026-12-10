-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib

-- Lax793645.ConstructionData
section
namespace Lax793645.ConstructionData.Frames.IndependentParade
end Lax793645.ConstructionData.Frames.IndependentParade

namespace Lax793645.ConstructionData.Frames.OneAnalyticParameters
end Lax793645.ConstructionData.Frames.OneAnalyticParameters

namespace Lax793645.ConstructionData.Frames.OneDurable
end Lax793645.ConstructionData.Frames.OneDurable

namespace Lax793645.ConstructionData.Frames.OneEarnsScore
end Lax793645.ConstructionData.Frames.OneEarnsScore

namespace Lax793645.ConstructionData.Frames.OneGenericBeams
end Lax793645.ConstructionData.Frames.OneGenericBeams

namespace Lax793645.ConstructionData.Frames.OneLead
end Lax793645.ConstructionData.Frames.OneLead

namespace Lax793645.ConstructionData.Frames.OneLoupe
end Lax793645.ConstructionData.Frames.OneLoupe

namespace Lax793645.ConstructionData.Frames.OnePaint
end Lax793645.ConstructionData.Frames.OnePaint

namespace Lax793645.ConstructionData.Frames.OneProtectedVolley
end Lax793645.ConstructionData.Frames.OneProtectedVolley

namespace Lax793645.ConstructionData.Frames.OneScalarRecipe
end Lax793645.ConstructionData.Frames.OneScalarRecipe

namespace Lax793645.ConstructionData.Frames.OneShipped
end Lax793645.ConstructionData.Frames.OneShipped

namespace Lax793645.ConstructionData.Frames.OneUnaryParameters
end Lax793645.ConstructionData.Frames.OneUnaryParameters

namespace Lax793645.ConstructionData.Frames.OneVeil
end Lax793645.ConstructionData.Frames.OneVeil

namespace Lax793645.ConstructionData.Frames.PairCode
end Lax793645.ConstructionData.Frames.PairCode

namespace Lax793645.ConstructionData.Frames.TensorIdentities
end Lax793645.ConstructionData.Frames.TensorIdentities

namespace Lax793645.ConstructionData.Frames.oneAbbey
end Lax793645.ConstructionData.Frames.oneAbbey

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.ProjData
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.ProjData

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.SubLaw
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.SubLaw

namespace Lax793645.ConstructionData.Frames.OneParameters.Complete
end Lax793645.ConstructionData.Frames.OneParameters.Complete

namespace Lax793645.ConstructionData.Frames.OneQuill.OneBaseSteady
end Lax793645.ConstructionData.Frames.OneQuill.OneBaseSteady

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.Holes.graph
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.Holes.graph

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

theorem char_two {V : Type*} [AddCommGroup V] [Module F V] (x : V) : x+x=0 :=
  ZModModule.add_self x

section Linear

variable {I J K L R S : Type} [Fintype I] [Fintype J]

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

theorem liftM_def (P : Mat K I) (Q : Mat L J) (A : Mat I J) :
    liftM P Q A = P* A* Qᵀ := rfl

variable [Fintype K] [Fintype L]

theorem liftM_comp (P : Mat K I) (Q : Mat L J) (P' : Mat R K) (Q' : Mat S L)
    (A : Mat I J) :
    liftM P' Q' (liftM P Q A) = liftM (P'* P) (Q'* Q) A := by
  simp only [liftM_def, Matrix.transpose_mul,Matrix.mul_assoc]

theorem mat_left_inv [DecidableEq I] {P : Mat K I} (hp : Function.Injective P.mulVec) :
    ∃ Q : Mat I K, Q* P = 1 := by
  classical
  have hp' : Function.Injective (P.mulVecLin) := hp
  obtain ⟨f,hf⟩ := P.mulVecLin.exists_leftInverse_of_injective (LinearMap.ker_eq_bot.mpr hp')
  refine ⟨LinearMap.toMatrix' f, ?_⟩
  apply Matrix.toLin'.injective
  rw [Matrix.toLin'_mul]
  simp only [Matrix.toLin'_one]
  change ((LinearMap.toMatrix').symm _) ∘ₗ _ = _
  rw [LinearEquiv.symm_apply_apply]
  exact hf

theorem liftM_inj {P : Mat K I} {Q : Mat L J} (hp : Function.Injective P.mulVec)
    (hq : Function.Injective Q.mulVec) : Function.Injective (liftM P Q) := by
  classical
  obtain ⟨P', hP⟩ := mat_left_inv hp
  obtain ⟨Q', hQ⟩ := mat_left_inv hq
  intro A B hab
  have hh := congrArg (liftM P' Q') hab
  rw [liftM_comp,liftM_comp,hP,hQ] at hh
  simpa only [liftM_def, Matrix.one_mul, Matrix.transpose_one,
    Matrix.mul_one] using hh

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

abbrev rk {V W : Type} [AddCommGroup V] [Module F V]
    [AddCommGroup W] [Module F W] (f : V →ₗ[F] W) := dim (LinearMap.range f)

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

/-- A base-coordinate slice of a vector in the product coordinate space. -/
def selectorSlice (i : T) : Vec (S × T) →ₗ[F] Vec S where
  toFun x a := x (a,i)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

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

def degree (g : ℕ) := min 2 (g-1)

def edge {g : ℕ} (l d : Tag g) (h : (SimpleGraph.cycleGraph g).Adj l d) : Comp g :=
  if hl : l < d then ⟨(l,d),hl,h⟩ else
    ⟨(d,l),lt_of_le_of_ne (le_of_not_gt hl) h.ne.symm,h.symm⟩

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

abbrev tagDegree := Lax793645.ConstructionData.Frames.CycleGeometry.degree

def inc {g : ℕ} (e : Comp g) (l : Tag g) := e.val.1=l ∨ e.val.2=l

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

/-- O-blocks disallowed at l are set to zero. -/
def allows {g n} (l : Tag g) (z : Base g n) :=
  ∀ d t : Tag g, ¬ allowed d l → ∀ i : Fin n, z (Block.O d t,i) = 0

def Wtag (n : ℕ) (l : Tag p.g) : Space (Moment p n) :=
  Submodule.span F {m | ∃ s z, allows l z ∧ m = mom p s z}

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

def Xspace (p : Shape) (n : ℕ) : Space (Profile p n) :=
  (Submodule.pi Set.univ (fun l => Wtag p n l)).map (cut p n)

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

def unit (p : A × A) := ¬H.rel p.1 p.2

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

theorem linTensor_val {V : Type} [AddCommGroup V] [Module F V] (a b : V →ₗ[F] F)
    (x y : V) : linTensor a b x y = a x * b y := rfl

variable {p : Shape} {n N : ℕ}

def T0 (p : Shape) (n : ℕ) : Profile p n →ₗ[F] Pdual p n :=
  linTensor (role p n) (role p n) +
    ∑ i : Tag p.g, (linTensor (roleT p n i) (sharedT p n i) +
      linTensor (sharedT p n i) (roleT p n i))

theorem T0_val (x y : Profile p n) : T0 p n x y =
    role p n x * role p n y +
      ∑ i : Tag p.g, (roleT p n i x * sharedT p n i y + sharedT p n i x * roleT p n i y) := by
  simp only [T0,LinearMap.add_apply,LinearMap.sum_apply,linTensor_val]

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

theorem Tsym_val (m : Mixer p n) (x y : Profile p n) :
    Tsym m x y = T0 p n x y + (B1 m x y + B1 m y x) := by
  change (T0 p n + (B1 m + _)) x y = _
  simp

theorem T_swap (m : Mixer p n) (x y : Profile p n) : Tsym m x y = Tsym m y x := by
  simp only [Tsym_val,T0_val]
  refine congrArg₂ (· + ·) (congrArg₂ (· + ·) (mul_comm _ _)
    (Finset.sum_congr rfl fun i _ => ?_)) (add_comm _ _)
  rw [mul_comm (roleT p n i x),mul_comm (sharedT p n i x),add_comm]

def grad (m : Mixer p n) (x : Profile p n) := role p n + Tsym m x

theorem grad_val (m : Mixer p n) (x y : Profile p n) :
    grad m x y = role p n y + Tsym m x y := rfl

abbrev Ambient (p : Shape) (N : ℕ) := Comp p.g → Mat (Fin N) (Fin N)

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

/-- All positive mass is supported on `p`. We use the equivalent contrapositive with
zero mass (and supply nonnegativity wherever we speak of a law). -/
def carried (w : Wgt α) (p : α → Prop) := ∀ x : α, ¬ p x → w x = 0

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

def pairW (w : Wgt α) (v : Wgt β) : Wgt (α × β) := fun p => w p.1 * v p.2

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

abbrev num (I : Type) [Fintype I] : ℝ := (Fintype.card I:ℝ)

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

def onSide {A : Type} (x : A × A) (b : Bool) := if b then x.1 else x.2

abbrev Chan (p : Shape) := Fin p.h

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

def fee (N : ℕ) (ζ : ℝ) (t : ℕ) := bp (-(1-ζ)* t* N)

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

def cdSign (p : Shape) {N} (S : Cov p N) (i : Bool) :=
  ∑ e : Comp p.g,dim (S (e,i))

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

def diagO := ∑ d : Tag g, ∑ t,q (.inl (d,t))

def sumBit := q.diagO+q (.inr ())

end Digest

def dialed (p : Shape) {n} (l : Tag p.g) (f : Flavor p.g) (x : Knobs p.g n) :=
  (scan p l f x).sumBit

def spins (p : Shape) (n : ℕ) : Wgt (Knobs p.g n) := draws (Block p.g) unif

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

abbrev HMat (p : Shape) (N : ℕ) := Mat (Fin N) (Chan p)

abbrev HFrame (p : Shape) (N : ℕ) := HMat p N × HMat p N

abbrev HCube (p : Shape) (N : ℕ) := Comp p.g → HFrame p N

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

abbrev PhasePair (p : Shape) (N : ℕ) := HCube p N × HCube p N

abbrev Party := Vec Bool

def uPhase (p : Shape) {N} (v : HCube p N) : Ambient p N →ₗ[F] F :=
  ∑ e : Comp p.g, mpair ((v e).2*(v e).1ᵀ) ∘ₗ LinearMap.proj e

def joinPhase (p : Shape) {N} (v : PhasePair p N) (o : Party) :=
  ∑ b : Bool, o b • uPhase p (onSide v b)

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

def unary (i : Bool) : Party := Pi.single i 1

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

def loseA (_ : Shape) (N x y : ℕ) := bp (-((x:ℝ)+y)* N+0.01* N)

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

def exponentErr (p : Shape) (m b : ℕ) (c : ℝ) :=
  let s := 2^m*(2* b)
  ((2:ℝ)^s*(2:ℝ)^s)* c^b + bp (- (p.h:ℝ)* b/2)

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

def rhUp (H c : ℝ) := (c/2)⁻¹ * H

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

abbrev Route (I G : Type) := I → G

variable [Fintype G]

variable [DecidableEq I] [DecidableEq J] [DecidableEq G]

variable {f : Route I G}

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

open scoped BigOperators

open Matrix Module LinearMap Submodule Finset Function

variable {p : Shape} {n N : ℕ}

variable {I J K A B : Type} [Fintype I] [Fintype J] [Fintype K]

variable [DecidableEq I] [DecidableEq J] [DecidableEq K]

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

def silent (w : Pdual p n) := ∀ x, x∈Xspace p n → w x=0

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

/-- One set of linear coordinates works for every status of the prefix
(in particular, both possible diagonal bits). -/
def HasLinearCells (f : Q→ V→ A) (R : ℕ) : Prop :=
  ∃ r : ℕ,r≤ R ∧ ∃ L : V→ₗ[F] Vec (Fin r),∃ φ : Q→ Vec (Fin r)→ A,
    ∀ q x,f q x=φ q (L x)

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

def maxSpan (m b r : ℕ) := r*(2^m*(2* b))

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

def inTiles (T : Tiles A) := fun x:A => ∃ i∈ T,x∈i

def apart (T : Tiles A) :=
  ∀ x,∀ S∈T, ∀ F∈ T,x∈S→ x∈F→ S=F

def partMass (w : Wgt A) (S : Finset A) := pr w (fun x => x∈S)

def partW (w : Wgt A) (S : Finset A) := onW w (fun x => x∈S)

def allMass (w : Wgt A) (T : Tiles A) := pr w (inTiles T)

def allW (w : Wgt A) (T : Tiles A) := onW w (inTiles T)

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

def mstep (r : ℕ) := 100* r+10

def Bstep (r : ℕ) := 2^(mstep r)*2

def denomStep (r : ℕ) := 10000*(r+1)^2* Bstep r

def stage (g r : ℕ) (D : ℝ) := 2* r* num (Comp g)+D+1

def pcoef (g r : ℕ) (D : ℝ) :=
  12* Bstep r+2*(denomStep r:ℝ)* stage g r D

def tinyPhase (g r : ℕ) (D : ℝ) := bp (-(pcoef g r D))

def warn := bp (-10)

def coin : ℝ := 0.0001

def heatloss (r k : ℕ) := 0.001 / (4*(r:ℝ)+k+1 : ℝ)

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

def named (P : A×A → Prop) (C : ℝ) :=
  ∃ k : ℕ,(k:ℝ) ≤ C ∧ ∃ S : Fin k → A → Prop,∀ y,∃ i,∀ x,P (x,y)↔S i x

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

def shine (N : ℕ) := bp (0.01* N)

def edgeError (N : ℕ) := bp (-0.005* N)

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

def allSide : Party := fun _ => 1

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

abbrev Quad := Party × Party

def repeatQ (i : F) : Quad := (fun _ => i,fun _ => i)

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

def active : PredictionClass→ Bool→ Prop
| dusk,_=> False
| dawn i,j=> i=j
| twinned,_=> True
| noon,_=> True

def firstBit (α : Party) (i : Bool) := 1+α i

def lit (c : PredictionClass) (α : Party) :=
  (∀ i,¬c.active i → firstBit α i=0) ∧
    (c=twinned → α true=α false)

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

def compatible (α : Party) (x : F) : PredictionClass→ Quad→ Prop
| dusk,v=> v=repeatQ x
| dawn i,v=> v.1 i+v.2 i=firstBit α i
| twinned,v=> dotProduct allSide v.1 +dotProduct allSide v.2=0
| noon,_=> True

end PredictionClass

open PredictionClass

def glint (p : Shape) {n} (x : Bool → Profile p n) := ∑ i, role p n (x i)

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

def rank (q : PreparationParameters) := 2* q.e + 2

def leafOld (q : PreparationParameters) : ℝ := ↑q.D+q.e+2

def leafNew (q : PreparationParameters) : ℝ := q.leafOld+q.u+q.s+2

def spJoint (q : PreparationParameters) : ℝ := (q.D:ℝ)+1

def spear (q : PreparationParameters) := bp (100)* q.L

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

abbrev Hyperbolic (h : ℕ) := (Fin h→ QField)×(Fin h→ QField)

def hyperbolicQuadratic (h : ℕ) : QuadraticForm QField (Hyperbolic h) :=
  LinearMap.BilinMap.toQuadraticMap
    ((dotProductBilin QField QField : (Fin h→ QField)→ₗ[QField]
      (Fin h→ QField)→ₗ[QField] QField).compl₁₂
      (LinearMap.fst QField _ _) (LinearMap.snd QField _ _))

theorem hyperbolic_apply (h : ℕ) (v : Hyperbolic h) :
    hyperbolicQuadratic h v=dotProduct v.1 v.2 := rfl

theorem hyperbolic_polar (h : ℕ) (v w : Hyperbolic h) :
    (hyperbolicQuadratic h).polarBilin v w=dotProduct v.1 w.2+dotProduct w.1 v.2 := by
  rw [QuadraticMap.polarBilin_apply_apply,QuadraticMap.polar]
  simp only [hyperbolic_apply,Prod.fst_add,Prod.snd_add,add_dotProduct,dotProduct_add]
  ring

theorem hyperbolic_nondegenerate (h : ℕ) :
    (hyperbolicQuadratic h).polarBilin.Nondegenerate := by
  constructor
  · intro v hv
    apply Prod.ext
    · funext i
      have hi := hv (0,Pi.single i 1)
      change (hyperbolicQuadratic h).polarBilin v (0,Pi.single i 1)=0 at hi
      rw [hyperbolic_polar] at hi
      simpa using hi
    · funext i
      have hi := hv (Pi.single i 1,0)
      change (hyperbolicQuadratic h).polarBilin v (Pi.single i 1,0)=0 at hi
      rw [hyperbolic_polar] at hi
      simpa using hi
  · intro v hv
    apply Prod.ext
    · funext i
      have hi := hv (0,Pi.single i 1)
      change (hyperbolicQuadratic h).polarBilin (0,Pi.single i 1) v=0 at hi
      rw [hyperbolic_polar] at hi
      simpa using hi
    · funext i
      have hi := hv (Pi.single i 1,0)
      change (hyperbolicQuadratic h).polarBilin (Pi.single i 1,0) v=0 at hi
      rw [hyperbolic_polar] at hi
      simpa using hi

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

def hyperbolicCoordinates (h : ℕ) :
    (HyperbolicIdx h→ QField)≃ₗ[QField]Hyperbolic h :=
  LinearEquiv.sumArrowLequivProdArrow _ _ _ _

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

theorem linear_image_dimension_growth {V W : Type} [AddCommGroup V] [Module F V]
    [AddCommGroup W] [Module F W] [FiniteDimensional F V]
    (f : V→ₗ[F]W) (S T : Space V) (hST : S≤ T) :
    dim (T.map f)-dim (S.map f)≤ dim T-dim S := by
  let fS:=f.comp S.subtype
  let fT:=f.comp T.subtype
  let g : fS.ker→ₗ[F]fT.ker:=
    ((Submodule.inclusion hST).comp fS.ker.subtype).codRestrict fT.ker (fun x=> x.property)
  have hg : Function.Injective g := by
    intro x y h
    apply Subtype.ext
    apply Subtype.ext
    exact congrArg (fun z : fT.ker=>(z.val:V)) h
  have hk:=LinearMap.finrank_le_finrank_of_injective hg
  have hs:=fS.finrank_range_add_finrank_ker
  have ht:=fT.finrank_range_add_finrank_ker
  have hrS : fS.range=S.map f := by rw [LinearMap.range_comp,Submodule.range_subtype]
  have hrT : fT.range=T.map f := by rw [LinearMap.range_comp,Submodule.range_subtype]
  rw [hrS] at hs
  rw [hrT] at ht
  have hm:=Submodule.finrank_mono hST
  change dim fS.ker≤ dim fT.ker at hk
  change dim (S.map f)+dim fS.ker=dim S at hs
  change dim (T.map f)+dim fT.ker=dim T at ht
  omega

variable {I : Type} [Fintype I] {V : I→ Type}
  [∀ i,AddCommGroup (V i)] [∀ i,Module F (V i)]

/-- Close a pin space under the coordinate block projections. -/
def blockClosure (S : Space (∀ i,V i)) : Space (∀ i,V i) :=
  Submodule.pi Set.univ (fun i=> S.map (LinearMap.proj i))

omit [Fintype I] in
theorem le_blockClosure (S : Space (∀ i,V i)) : S≤ blockClosure S := by
  intro x hx
  exact Submodule.mem_pi.mpr (fun i _=>⟨x,hx,rfl⟩)

omit [Fintype I] in
theorem blockClosure_projection (S : Space (∀ i,V i)) (i : I) :
    (blockClosure S).map (LinearMap.proj i)=S.map (LinearMap.proj i) := by
  apply le_antisymm
  · rintro _ ⟨x,hx,rfl⟩
    exact (Submodule.mem_pi.mp hx) i (Set.mem_univ i)
  · exact Submodule.map_mono (le_blockClosure S)

omit [Fintype I] in
theorem blockClosure_idempotent (S : Space (∀ i,V i)) :
    blockClosure (blockClosure S)=blockClosure S := by
  unfold blockClosure
  congr 1
  funext i
  exact blockClosure_projection S i

def blockClosureEquiv (S : Space (∀ i,V i)) :
    blockClosure S≃ₗ[F](∀ i,S.map (LinearMap.proj i)) where
  toFun x i:=⟨x.val i,(Submodule.mem_pi.mp x.property) i (Set.mem_univ i)⟩
  invFun x:=⟨fun i=>(x i).val,Submodule.mem_pi.mpr (fun i _=>(x i).property)⟩
  left_inv _:=rfl
  right_inv _:=rfl
  map_add' _ _:=rfl
  map_smul' _ _:=rfl

variable [∀ i,FiniteDimensional F (V i)]

theorem blockClosure_dimension (S : Space (∀ i,V i)) :
    dim (blockClosure S)=∑ i,dim (S.map (LinearMap.proj i)) := by
  unfold dim
  rw [(blockClosureEquiv S).finrank_eq]
  exact Module.finrank_pi_fintype F

/-- Closing a new t-dimensional extension of an already closed pin space
adds at most one copy of t for each coordinate block. -/
theorem blockClosure_dimension_step (S T : Space (∀ i,V i)) (hST : S≤ T)
    (hS : blockClosure S=S) :
    dim (blockClosure T)-dim S≤ Fintype.card I*(dim T-dim S) := by
  have h (i : I) : dim (T.map (LinearMap.proj i))≤
      dim (S.map (LinearMap.proj i))+(dim T-dim S) := by
    have hi:=linear_image_dimension_growth (LinearMap.proj i) S T hST
    omega
  have hh:=Finset.sum_le_sum (s:=Finset.univ) (fun i _=> h i)
  rw [Finset.sum_add_distrib,←blockClosure_dimension,←blockClosure_dimension,hS] at hh
  simp only [Finset.sum_const,Finset.card_univ,smul_eq_mul] at hh
  omega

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

def imagePinAgree (X : A→ C→ Mat (Fin N) I) (P : ImagePin C I N) (x : A) :=
  ∀ e,∀ v∈P.sp e,X x e*ᵥv=P.target e*ᵥv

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

def imagePinClear (X : A→ C→ Mat (Fin N) I) (a : ImagePin C I N) (ζ : ℝ) (w : Wgt A) :=
  ∀ b : ImagePin C I N,pr w (imagePinAgree X b)≤
    fee N ζ (imagePlanRank (a.sp⊔b.sp)-imagePlanRank a.sp)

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

def imageDustPin : ImagePin C I N:=⟨⊥,0⟩

structure ImageRipe (X : A→ C→ Mat (Fin N) I) (cl : ImageClosure C I c)
    (w μ : Wgt A) (S : Finset A) (a : ImagePin C I N) (D ζ : ℝ) (K : ℕ) : Prop where
  pos : 0< partMass w S
  fixpin : ∀ x∈S,imagePinAgree X a x
  closed : cl.close a.sp=a.sp
  bound : imagePlanRank a.sp≤ K
  clear : imagePinClear X a ζ (partW w S)
  density x : partW w S x≤ bp (D* N)*μ x

structure ImageLeafMixture (A C I : Type) [Fintype C] [Fintype I] (N : ℕ) where
  T : Tiles A
  pin : Finset A→ ImagePin C I N

namespace ImageLeafMixture

variable (s : ImageLeafMixture A C I N)

def poller (x : A) : ImagePin C I N:=
  open scoped Classical in
  if h : inTiles s.T x then s.pin h.choose else imageDustPin

def rooting (x : A):=(s.poller x).sp

def amount (w : Wgt A):=allMass w s.T

def sap (w : Wgt A):=allW w s.T

def within (P : A→ Prop):=∀ i∈s.T,∀ x∈i,P x

structure strength (X : A→ C→ Mat (Fin N) I) (cl : ImageClosure C I c)
    (w μ : Wgt A) (D ζ : ℝ) (K : ℕ) : Prop where
  part : apart s.T
  leaf : ∀ i∈s.T,ImageRipe X cl w μ i (s.pin i) D ζ K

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

/-- Squares in a subspace, over the binary field. -/
def quadraticSquares (S : Space (Vec I)) : Space (Mat I I) :=
  Submodule.span F {W | ∃ x∈S,W=vecMulVec x x}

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

theorem quadratic_moment_injective (P : Vec I→ₗ[F]Vec A)
    (hP : Function.Injective P) : Function.Injective (quadraticMomentMap P) := by
  classical
  have hi : Function.Injective (LinearMap.toMatrix' P).mulVec := by
    intro x y he
    exact hP (by simpa only [LinearMap.toMatrix'_mulVec] using he)
  exact liftM_inj hi hi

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

def jointProjection (b : B) : Vec (D×B)→ₗ[F]Vec D where
  toFun v d:=v (d,b)
  map_add' _ _:=rfl
  map_smul' _ _:=rfl

def jointInjection (b : B) : Vec D→ₗ[F]Vec (D×B) where
  toFun v x:=if x.2=b then v x.1 else 0
  map_add' _ _:=by ext x; by_cases h : x.2=b <;> simp [h]
  map_smul' _ _:=by ext x; by_cases h : x.2=b <;> simp [h]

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

abbrev JointRay (p : Shape) (n : ℕ) := Vec (Row p n×Bool)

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

theorem one_primal_injective {m : Mixer p n} {o : OneOrient p n N}
    (ho : oneFrameLaw m o) (e : Comp p.g) : Function.Injective (onePrimal (o e)) := by
  intro x y he
  exact congrArg Prod.fst ((ho e).1 he)

theorem one_moment_injective {m : Mixer p n} {o : OneOrient p n N}
    (ho : oneFrameLaw m o) : Function.Injective (oneMomentEmbed o) := by
  intro x y he
  funext e
  exact quadratic_moment_injective _ (one_primal_injective ho e) (congrFun he e)

/-- The hole definition uses the new single-frame embedding and functional. -/
def oneHole (m : Mixer p n) (x y : OneOrient p n N) : Prop :=
  oneFrameLaw m x ∧ oneFrameLaw m y ∧ ∃ v w : Profile p n,
    v∈Xspace p n ∧ w∈Xspace p n ∧
    oneMomentEmbed x v=oneMomentEmbed y w ∧
    (∀ i∈Xspace p n,oneFunctional y (oneMomentEmbed x i)=grad m v i) ∧
    (∀ i∈Xspace p n,oneFunctional x (oneMomentEmbed y i)=grad m w i) ∧
    role p n v+role p n w=1

theorem one_hole_sym {m : Mixer p n} {x y : OneOrient p n N}
    (h : oneHole m x y) : oneHole m y x := by
  obtain ⟨hx,hy,v,w,hv,hw,he,h,g,hp⟩:=h
  exact ⟨hy,hx,w,v,hw,hv,he.symm,g,h,(add_comm _ _).trans hp⟩

theorem one_hole_irrefl (m : Mixer p n) (x : OneOrient p n N) : ¬oneHole m x x := by
  rintro ⟨hx,_,v,w,_,_,he,_,_,hp⟩
  rw [one_moment_injective hx he,char_two] at hp
  exact zero_ne_one hp

theorem one_hole_triangle {m : Mixer p n} {x y z : OneOrient p n N}
    (h1 : oneHole m x y) (h2 : oneHole m y z) : ¬oneHole m x z := by
  intro h3
  obtain ⟨_,_,a,b,ha,hb,hab,u1,u2,p1⟩:=h1
  obtain ⟨_,_,c,d,hc,hd,hcd,u3,u4,p2⟩:=h2
  obtain ⟨_,_,e,f,he,hf,hef,u5,u6,p3⟩:=h3
  have hx : grad m b c=grad m f d := by rw [←u2 _ hc,←u6 _ hd,hcd]
  have hy : grad m a e=grad m d f := by rw [←u1 _ he,←u4 _ hf,hef]
  have hz : grad m e a=grad m c b := by rw [←u5 _ ha,←u3 _ hb,hab]
  simp only [grad_val] at hx hy hz
  let A:=role p n
  let T:=Tsym m
  have cancel (x y : F) (he : x=y) : x+y=0 := by rw [he,char_two]
  have ht (u v) : T u v+T v u=0:=cancel _ _ (T_swap m _ _)
  have hp : (A a+A b)+(A c+A d)+(A e+A f)=0 := by
    change A _+T _ _=A _+T _ _ at hx hy hz
    calc
      (A a+A b)+(A c+A d)+(A e+A f)
        = ((A c+T b c)+(A d+T f d))+
          ((A e+T a e)+(A f+T d f))+
          ((A a+T e a)+(A b+T c b)) := by
            symm
            calc
              _ = ((A a+A b)+(A c+A d)+(A e+A f))+
                (T b c+T c b)+(T f d+T d f)+(T a e+T e a) := by ac_rfl
              _ = _ := by simp only [ht,add_zero]
      _ = 0 := by rw [cancel _ _ hx,cancel _ _ hy,cancel _ _ hz]; simp
  unfold A at hp
  rw [p1,p2,p3,char_two,zero_add] at hp
  exact one_ne_zero hp

def oneRawHoles (m : Mixer p n) : Holes (OneOrient p n N) where
  rel:=oneHole m
  sym:=one_hole_sym
  irr:=one_hole_irrefl m
  ntri:=one_hole_triangle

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

abbrev UnitChannels (h : ℕ) := Bool→ Hyperbolic h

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

abbrev OneUnitFull (p : Shape) (n : ℕ) := JointRay p n×UnitChannels p.h

variable {p : Shape} {n N : ℕ}

def oneUnitMap (x : OneUnit p n N) (e : Comp p.g) :
    OneUnitFull p n→ₗ[F]Vec (HyperbolicIdx N) :=
  ∑ i,(x i e).comp
    (((jointProjection i).comp (LinearMap.fst F _ _)).prod
      ((LinearMap.proj i).comp (LinearMap.snd F _ _)))

def oneUnitActual (x y : OneUnit p n N) (e : Comp p.g) :
    OneUnitFull p n→ₗ[F]OneUnitFull p n→ₗ[F]F :=
  (hyperbolicMatrix N).toQuadraticForm'.polarBilin.compl₁₂ (oneUnitMap x e) (oneUnitMap y e)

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

def coordinateClosure (E : Vec I≃ₗ[F](∀ j,V j)) (P : Space (Vec I)) : Space (Vec I) :=
  (blockClosure (P.map E.toLinearMap)).map E.symm.toLinearMap

theorem coordinate_closure_map (E : Vec I≃ₗ[F](∀ j,V j)) (P : Space (Vec I)) :
    (coordinateClosure E P).map E.toLinearMap=blockClosure (P.map E.toLinearMap) := by
  rw [coordinateClosure,←Submodule.map_comp]
  simp

theorem le_coordinate_closure (E : Vec I≃ₗ[F](∀ j,V j)) (P : Space (Vec I)) :
    P≤ coordinateClosure E P := by
  intro v hv
  exact ⟨E v,le_blockClosure _ ⟨v,hv,rfl⟩,E.symm_apply_apply v⟩

theorem coordinate_closure_idempotent (E : Vec I≃ₗ[F](∀ j,V j)) (P : Space (Vec I)) :
    coordinateClosure E (coordinateClosure E P)=coordinateClosure E P := by
  change (blockClosure ((coordinateClosure E P).map E.toLinearMap)).map E.symm.toLinearMap=_
  rw [coordinate_closure_map,blockClosure_idempotent]
  rfl

theorem coordinate_closure_growth (E : Vec I≃ₗ[F](∀ j,V j)) (P Q : Space (Vec I))
    (hPQ : P≤ Q) (hP : coordinateClosure E P=P) :
    dim (coordinateClosure E Q)-dim P≤ Fintype.card J*(dim Q-dim P) := by
  have hp : blockClosure (P.map E.toLinearMap)=P.map E.toLinearMap :=
    (coordinate_closure_map E P).symm.trans (congrArg (Submodule.map E.toLinearMap) hP)
  have h:=blockClosure_dimension_step (P.map E.toLinearMap) (Q.map E.toLinearMap)
    (Submodule.map_mono hPQ) hp
  have he : dim (coordinateClosure E Q)=dim (blockClosure (Q.map E.toLinearMap)):=
    E.symm.finrank_map_eq _
  change dim (blockClosure (Q.map E.toLinearMap))-dim (P.map E.toLinearMap)≤
    Fintype.card J*(dim (Q.map E.toLinearMap)-dim (P.map E.toLinearMap)) at h
  rw [he]
  simpa only [dim,LinearEquiv.finrank_map_eq] using h

variable {C : Type} [Fintype C]

/-- Closing every component under the same coordinate blocks has the
same closure factor; the number of components does not inflate it. -/
def coordinateImageClosure (E : Vec I≃ₗ[F](∀ j,V j)) : ImageClosure C I (Fintype.card J) where
  close P e:=coordinateClosure E (P e)
  extensive P e:=le_coordinate_closure E (P e)
  idempotent P:=funext (fun e=> coordinate_closure_idempotent E (P e))
  growth P Q hPQ hP:=by
    have hg (e : C) : dim (coordinateClosure E (Q e))≤
        dim (P e)+Fintype.card J*(dim (Q e)-dim (P e)) := by
      have h:=coordinate_closure_growth E (P e) (Q e) (hPQ e) (congrFun hP e)
      omega
    have hh:=Finset.sum_le_sum (s:=Finset.univ) (fun e _=> hg e)
    rw [Finset.sum_add_distrib,←Finset.mul_sum] at hh
    have hd : (∑ e,(dim (Q e)-dim (P e)))=imagePlanRank Q-imagePlanRank P := by
      rw [imagePlanRank,imagePlanRank,Finset.sum_tsub_distrib]
      exact fun e _=> Submodule.finrank_mono (hPQ e)
    rw [hd] at hh
    change imagePlanRank (fun e=> coordinateClosure E (Q e))≤
      imagePlanRank P+Fintype.card J*(imagePlanRank Q-imagePlanRank P) at hh
    omega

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

instance oneBlockSlotsDecidable (p : Shape) (n : ℕ) (b : OneBlock) : DecidableEq (oneBlockSlots p n b) := by
  cases b <;> dsimp only [oneBlockSlots] <;> infer_instance

abbrev OneColumn (p : Shape) (n : ℕ) := Σ b : OneBlock,oneBlockSlots p n b

def oneBlockCoordinates (p : Shape) (n : ℕ) :
    Vec (OneColumn p n)≃ₗ[F](∀ b : OneBlock,Vec (oneBlockSlots p n b)) where
  toFun v b i:=v ⟨b,i⟩
  invFun v i:=v i.1 i.2
  left_inv _:=rfl
  right_inv _:=rfl
  map_add' _ _:=rfl
  map_smul' _ _:=rfl

def oneNominalCoordinates (p : Shape) (n : ℕ) : Vec (OneColumn p n)≃ₗ[F]OneUnitFull p n where
  toFun v:=(fun ri=> v ⟨Sum.inl ri.2,ri.1⟩,
    fun i=>(fun j=> v ⟨Sum.inr (Sum.inl i),j⟩,fun j=> v ⟨Sum.inr (Sum.inr i),j⟩))
  invFun v k:=match k with
    | ⟨Sum.inl i,r⟩=> v.1 (r,i)
    | ⟨Sum.inr (Sum.inl i),j⟩=>((v.2 i).1) j
    | ⟨Sum.inr (Sum.inr i),j⟩=>((v.2 i).2) j
  left_inv v:=by
    funext k
    rcases k with ⟨i,k⟩
    rcases i with i|i
    · rfl
    · cases i <;> rfl
  right_inv _:=rfl
  map_add' _ _:=rfl
  map_smul' _ _:=rfl

def oneAmbientCoordinates (N : ℕ) : Vec (HyperbolicIdx N)≃ₗ[F]Vec (Fin (2* N)) :=
  LinearEquiv.funCongrLeft F F
    (finSumFinEquiv.trans (finCongr (Nat.two_mul N).symm)).symm

def oneCoordinateImages {p : Shape} {n N : ℕ} (x : OneUnit p n N) (e : Comp p.g) :
    Mat (Fin (2* N)) (OneColumn p n) :=
  LinearMap.toMatrix' ((oneAmbientCoordinates N).toLinearMap.comp
    ((oneUnitMap x e).comp (oneNominalCoordinates p n).toLinearMap))

/-- The actual one-frame nominal columns split into P1, P2, X1, X2, Y1,
Y2. The resulting closure factor is exactly six. -/
def onePinClosure (p : Shape) (n : ℕ) : ImageClosure (Comp p.g) (OneColumn p n) 6 := by
  have hc : Fintype.card OneBlock=6:=by simp [OneBlock]
  exact hc ▸ coordinateImageClosure (oneBlockCoordinates p n)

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

abbrev OneFull (p : Shape) (n : ℕ) := QuadraticFull (Ray p n) (Vec (Fin p.h))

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

def quadraticPolarRead (q : QuadraticForm F V) (P : R→ₗ[F]V) :
    V→ₗ[F]Module.Dual F R:=P.dualMap.comp q.polarBilin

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

abbrev OneChannels (p : Shape) (N : ℕ) := Vec (HyperbolicIdx p.h)→ₗ[F]Vec (HyperbolicIdx N)

def oneChannelIn (p : Shape) (n : ℕ) : Vec (HyperbolicIdx p.h)→ₗ[F]OneFull p n:=
  (LinearMap.inr F _ _).comp (hyperbolicCoordinates p.h).toLinearMap

variable {p : Shape} {n N : ℕ}

def oneChannels (x : OneFrame p n N) : OneChannels p N:=x.comp (oneChannelIn p n)

def oneChannelPrice (p : Shape) := bp ((2*(p.h:ℝ))^2+2)

def oneCubePrice (p : Shape) := (oneChannelPrice p)^(Fintype.card (Comp p.g))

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

def oneDualCoordinates (N : ℕ) : Vec (HyperbolicIdx N)≃ₗ[F]Vec (Fin (2* N)) :=
  (LinearEquiv.funCongrLeft F F (Equiv.sumComm (Fin N) (Fin N))).trans
    (oneAmbientCoordinates N)

def splitChannelMatrix {A J : Type} [Fintype A] [Fintype J] :
    Mat A (J⊕J)≃ₗ[F](Mat A J×Mat A J) where
  toFun M:=(fun a j=> M a (Sum.inl j),fun a j=> M a (Sum.inr j))
  invFun M:=Matrix.fromCols M.1 M.2
  left_inv M:=by ext a j; cases j <;> rfl
  right_inv _:=rfl
  map_add' _ _:=rfl
  map_smul' _ _:=rfl

/-- Polar channel evaluations are a bijective change of coordinates on
the entire channel pair, so their uniform law is exactly the old free law. -/
def oneChannelPairEquiv (p : Shape) (N : ℕ) : OneChannels p N≃ₗ[F]HFrame p (2* N) :=
  (((LinearEquiv.arrowCongr (LinearEquiv.refl F (Vec (HyperbolicIdx p.h)))
    (oneDualCoordinates N)).trans LinearMap.toMatrix').trans splitChannelMatrix).trans
      (LinearEquiv.prodComm F _ _)

def onePhaseCube {p : Shape} {n N : ℕ} (o : OneOrient p n N) : HCube p (2* N) :=
  fun e=> oneChannelPairEquiv p N (oneChannels (o e))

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

def oneListens (x : OneUnit p n N) : PhasePair p (2* N):=
  (onePhaseCube (x true),onePhaseCube (x false))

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

def oneFreeColumns (p : Shape) (n : ℕ) (s : Label p.b) :
    Vec (Fin n)→ₗ[F]OneFull p n:=
  quadraticPrimalIn.comp (blockRay p n s Block.Z).mulVecLin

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

abbrev OneJointKey (p : Shape) (N : ℕ):=Comp p.g→ Vec (HyperbolicIdx N)

abbrev OneAtomKey (l : Tag p.g) (N : ℕ):=TagStar l→ Vec (HyperbolicIdx N)

abbrev OneAugur (p : Shape) (N : ℕ):=∀ l : Tag p.g,F→ OneAtomKey l N→ F

def OneLinearAugur (g : OneAugur p N) (R : ℕ):=∀ l,HasLinearCells (g l) R

def oneStarKey (l : Tag p.g) : OneJointKey p N→ₗ[F]OneAtomKey l N:=
  LinearMap.pi (fun e=> LinearMap.proj e.val)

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

def onePrimalKey (o : OneOrient p n N) : Ray p n→ₗ[F]OneJointKey p N:=
  LinearMap.pi (fun e=> onePrimal (o e))

def oneAtomKeyValue (o : OneOrient p n N) (l : Tag p.g) (s : Label p.b)
    (z : Base p.g n) : OneAtomKey l N:=oneStarKey l (onePrimalKey o (point p s z))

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

def unitLeftChannels (h : ℕ)
    (T : (A×UnitChannels h)→ₗ[F](B×UnitChannels h)→ₗ[F]F) (j : Bool) :
    A→ₗ[F]Hyperbolic h :=
  (LinearMap.BilinForm.toDual (hyperbolicQuadratic h).polarBilin
    (hyperbolic_nondegenerate h)).symm.toLinearMap.comp
    (T.compl₁₂ (LinearMap.inl F _ _)
      ((LinearMap.inr F _ _).comp (LinearMap.single F (fun _ : Bool=> Hyperbolic h) j)))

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

def onePrimalPins (P : ImagePlan (Comp p.g) (OneColumn p n)) (e : Comp p.g) : Space (JointRay p n):=
  (P e).map ((LinearMap.fst F _ _).comp (oneNominalCoordinates p n).toLinearMap)

def oneChannelPins (P : ImagePlan (Comp p.g) (OneColumn p n)) (i : Bool) (e : Comp p.g) :
    Space (Hyperbolic p.h):=
  (P e).map ((LinearMap.proj i).comp ((LinearMap.snd F _ _).comp (oneNominalCoordinates p n).toLinearMap))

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

def onePinSafe (P : Bool→ Comp p.g→ Space (Ray p n))
    (C : Bool→ Comp p.g→ Space (Hyperbolic p.h)) (x y : OneUnit p n N) : Prop :=
  ∀ e i j,∀ v∈P i e,
    unitLeftChannels p.h (oneUnitActual x y e) j (jointInjection i v)∈C j e→ v=0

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

def oneEndpointPrimalPins (P : ImagePlan (Comp p.g) (OneColumn p n))
    (i : Bool) (e : Comp p.g) : Space (Ray p n) :=
  (onePrimalPins P e).map (jointProjection i)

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

def oneEffectivePins (P : Bool→ Comp p.g→ Space (Ray p n)) (i : Bool) : Space (Profile p n) :=
  Xspace p n⊓Submodule.pi Set.univ (fun e=> quadraticSquares (P i e))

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

def oneMismatch (g : OneAugur p N) (w : Pdual p n) (l : Tag p.g)
    (s : Label p.b) (f : Flavor p.g) (o : OneOrient p n N) (y : Knobs p.g n):=
  w (useAtom p l s f y)≠g l (dialed p l f y) (oneAtomKeyValue o l s (lit f l y))

def onePostulates (o : OneOrient p n N) (g : OneAugur p N) (w : Pdual p n)
    (E : Finset (Label p.b)) (δ : ℝ):=
  ∀ s,s∉E→∀ l f,pr (spins p n) (oneMismatch g w l s f o)≤δ

def oneYoke (m : Mixer p n) (x : OneUnit p n N) (i : Bool) (u : Profile p n) (α : F):=
  oneInner x i+(Tsym m u+α • role p n)

def oneClaimed (x : OneUnit p n N) (g : Bool→ OneAugur p N) (m : Mixer p n)
    (w : Bool→ Profile p n) (α : Bool→ F) (L : Bool→ Finset (Label p.b)) (δ : ℝ):=
  ∀ i,onePostulates (x i) (g i) (oneYoke m x i (w i) (α i)) (L i) δ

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

def oneAssembly (g : Bool→ OneAugur p N) (i j : Bool) (s t : F) : OneAugur p N:=
  fun l q x=> s* g i l q x+t* g j l q x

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

/-- Both predictor values are functions of fixed linear rows. The same
function is used on the two diagonal slices. -/
structure OneAlgebraicRows (g : Bool → OneAugur p N) (R : ℕ) : Prop where
  rows : ∀ i, OneLinearAugur (g i) R
  sameSlice : ∀ i l q x, g i l q x = g i l 0 x

def oneLiteral (g : OneAugur p N) (r : F) :=
  ∀ l q x,g l q x=r* q

def oneInactive (g : Bool→ OneAugur p N) (α : Party) (i : Bool) :=
  firstBit α i=0 ∧ ∃ r,oneLiteral (g i) r

def oneCoincident (g : Bool→ OneAugur p N) (α : Party) :=
  α true=α false ∧ ∃ r,oneLiteral (oneAssembly g true false 1 1) r

def oneFiniteClass (g : Bool→ OneAugur p N) (α : Party) : PredictionClass := by
  classical
  exact if oneInactive g α true then
    if oneInactive g α false then dusk else dawn false
  else if oneInactive g α false then dawn true
  else if oneCoincident g α then twinned else noon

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

def oneDuality (N : ℕ) : Vec (Fin (2* N))≃ₗ[F]Vec (Fin (2* N)):=
  (oneAmbientCoordinates N).symm.trans (oneDualCoordinates N)

def oneDualImages (x : OneUnit p n N) (e : Comp p.g) : Mat (Fin (2* N)) (OneColumn p n):=
  LinearMap.toMatrix' (oneDuality N).toLinearMap* oneCoordinateImages x e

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

abbrev SymWidths (p : Shape) (r : ℕ) := Comp p.g→ Fin (r+1)

abbrev SymOffsetBasis (p : Shape) (r : ℕ) {N : ℕ} (S : SymCover p N) (q : SymWidths p r) :=
  ∀ e,Mat (Fin (dim (S e))) (Fin (q e).val)

abbrev SymOffsetCost (p : Shape) (r : ℕ) (q : SymWidths p r) :=
  ∀ e : Comp p.g,Mat (Fin (q e).val) (Fin (q e).val)

abbrev SymAtlas (p : Shape) (r : ℕ) {N : ℕ} (S : SymCover p N) :=
  Σ q : SymWidths p r,SymOffsetBasis p r S q×SymOffsetCost p r q

instance symAtlasFintype {p : Shape} {r N : ℕ} (S : SymCover p N) : Fintype (SymAtlas p r S) := by
  classical
  exact inferInstanceAs (Fintype (Σ q : SymWidths p r,SymOffsetBasis p r S q×SymOffsetCost p r q))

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

def onePrimalMatrix (P : OneFrame p n N) : Mat (Fin (2* N)) (Row p n):=
  LinearMap.toMatrix' ((oneAmbientCoordinates N).toLinearMap.comp (onePrimal P))

def oneHeatRate (p : Shape) (n N : ℕ) (ζ : ℝ) (q t : ℕ) :=
  bp (num (Row p n)* q+4* p.h* t)* fee (2* N) ζ (q+t)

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

abbrev OneCover (p : Shape) (N : ℕ) := Comp p.g→ Space (Vec (Fin (2* N)))

def oneCoverDimension (C : OneCover p N) : ℕ:=∑ e,dim (C e)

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

def oneSelectionPrice (p : Shape) (r n N : ℕ) (H ζ : ℝ) : Prop:=
  ∀ q t : ℕ,q≤ r→ t≤ r→ H* oneHeatRate p n N ζ q t≤ loseA p (2* N) q t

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

def oneImageProfile (o : OneOrient p n N) : Profile p n→ₗ[F]Ambient p (2* N) where
  toFun z e:=liftM (onePrimalMatrix (o e)) (onePrimalMatrix (o e)) (z e)
  map_add' z w:=by ext e a b; simp only [Pi.add_apply,map_add,Matrix.add_apply]
  map_smul' c z:=by ext e a b; simp only [Pi.smul_apply,map_smul,RingHom.id_apply,Matrix.smul_apply]

def oneMarkedDelta (x : OneUnit p n N) (marks : Bool→ Profile p n) : Ambient p (2* N):=
  oneImageProfile (x true) (marks true)+oneImageProfile (x false) (marks false)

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

abbrev OnePrimalPinFamily (p : Shape) (n N : ℕ) :=
  OneUnit p n N→ Bool→ Comp p.g→ Space (Ray p n)

abbrev OneChannelPinFamily (p : Shape) (n N : ℕ) :=
  OneUnit p n N→ Bool→ Comp p.g→ Space (Hyperbolic p.h)

def oneAcceptsPin (P : OnePrimalPinFamily p n N) (B : OneChannelPinFamily p n N)
    (x : OneUnit p n N×OneUnit p n N) :=onePinSafe (P x.1) (B x.2) x.1 x.2

def oneSecurePin (P : OnePrimalPinFamily p n N) (B : OneChannelPinFamily p n N)
    (x : OneUnit p n N×OneUnit p n N) :=oneAcceptsPin P B x ∧ oneAcceptsPin P B x.swap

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

def oneLeafStrength (s : OneLeafMixture p n N) (w : Wgt (OneUnit p n N))
    (m : Mixer p n) (D ζ : ℝ) (K : ℕ):=
  s.strength oneCoordinateImages (onePinClosure p n) w (oneUnitRaw m N) D ζ K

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

def oneGlimpseBill (p : Shape) (r : ℕ) (H : ℝ):=num (Comp p.g)*(H*2* bp ((r:ℝ)-p.h))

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

def oneQuest (p : Shape) (r k n N : ℕ) (H ε : ℝ) :=
  ∀ x : ℕ,x≤ r →
    bp ((x:ℝ)*(2* N))* bp (0.51* k*(2* N))*(H* oneHeatRate p n N ε x k)≤ bp (-0.2*(2* N))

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

def oneQuench (Δ : OneUnit p n N→ Ambient p (2* N))
    (x : OneUnit p n N×OneUnit p n N) : Quad :=
  (fun i=> joinPhase p (oneListens x.2) (unary i) (Δ x.1),
   fun i=> joinPhase p (oneListens x.1) (unary i) (Δ x.2))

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

def oneMatchUp (Δ : OneUnit p n N→ Ambient p (2* N)) (α : Party) (r : F)
    (c : PredictionClass) (x : OneUnit p n N×OneUnit p n N) :=
  c.compatible α r (oneQuench Δ x)

def oneExactInk (m : Mixer p n) (marks : OneUnit p n N→ Bool→ Profile p n)
    (x : OneUnit p n N) := ∀ i,silent (oneYoke m x i (marks x i) 1)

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

def oneScaleBill (p : Shape) (n N d : ℕ) (H : ℝ):=
  2* num (Comp p.g)* H* bp (num (Row p n)+d+3-2*(N:ℝ))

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

def oneNoSweepBudget (p : Shape) (N m b r : ℕ) (c ψ H : ℝ):=
  bp (2*(r:ℝ)* num (Comp p.g)*(2* N))*(H* oneCubePrice p^2*
    (exponentErr p m b c/ψ^(2^m*(2* b))))

/-- All numerical costs of the one-frame phase argument. The raw image
cap is the concrete quadratic-frame cap, not a two-frame assumption. -/
structure OnePhaseReady (p : Shape) (n N m b r k d : ℕ) (mix : Mixer p n)
    (c l ψ ε L H : ℝ) : Prop where
  hb : 1≤ b
  hm : 16* r< m
  hk : k≤ d
  hc : 0< c
  hc' : c≤1
  hl : 0< l
  hl' : l≤1
  hψ : 0<ψ
  hL : 0≤ L
  hH : 0≤ H
  hroom : Fintype.card (Row p n)+2* p.h+1≤ N
  hN : 5≤ N
  hchannels : 4* p.h+3≤ N
  cap : ∀ a : ImagePin (Comp p.g) (OneColumn p n) (2* N),
    pr (oneUnitRaw mix N) (imagePinAgree oneDualImages a)≤ fee (2* N) ε (imagePlanRank a.sp)
  noBranch : ψ+oneNoSweepBudget p N m b r c ψ H<0.005
  frames : oneScaleBill p n N (2* maxSpan m b r) L≤ c/2
  atlas (T : SymCover p (2* N)) (ht : oneCoverDimension T≤2* maxSpan m b r) :
    num (SymAtlas p r T)≤ bp (0.002*(2* N))
  price : oneSelectionPrice p r n N (rhUp L c) ε
  price' : oneSelectionPrice p r n N (rhUp (rhUp L c) l) ε
  localQ : oneQuest p r k n N (rhUp H c) ε
  testFailure : oneGlimpseBill p k (rhUp L c)+bp (-0.1*(2* N))< l^(k+1)
  testFailure' : 2* oneGlimpseBill p d (rhUp L c)≤ l/2
  beatSlack : 5* l+bp (-0.24*(2* N))<0.005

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

def oneFrameSide (m : Mixer p n) (x : OneUnit p n N):=∀ i,oneFrameLaw m (x i)

def onePreparationPins (q : PreparationParameters):=q.e+q.s

/-- A symmetric cover of dimension d gives a two-sided cover of dimension 2d. -/
def onePreparationCover (q : PreparationParameters):=2* q.d

structure OnePreparationAllows (q : PreparationParameters) : Prop where
  pos : 0< q.ζ
  small : q.ζ<1
  hL : 0≤ q.L
  bigS : q.leafOld+q.u+q.ζ≤((q.ζ/6)-(q.ζ/6)/4)* q.s

structure OneNascent (q : PreparationParameters) (m : Mixer p n)
    (w : Wgt (OneUnit p n N)) : Prop where
  law : IsLaw w
  border : oneBySide w m q.L
  total : ∀ x,w x≤ bp ((q.D:ℝ)*(2* N))* oneUnitRaw m N x

structure OneEntered (q : PreparationParameters) (m : Mixer p n)
    (w : Wgt (OneUnit p n N)) (s : OneLeafMixture p n N) : Prop where
  weight : (1/2:ℝ)≤ s.amount w
  strength : oneLeafStrength s w m q.leafOld q.ζ q.e
  onTile : s.within (fun x=> w x≠0 ∧ (oneRawHoles m).unit (x true,x false) ∧
    oneFrameSide m x)

def oneSeems (q : PreparationParameters) (m : Mixer p n) (s : OneLeafMixture p n N)
    (x : OneUnit p n N) (g : Bool→ OneAugur p N) (z : Bool→ Profile p n)
    (L : Bool→ Finset (Label p.b)) (α : Party) (ε : ℝ):=
  (∀ i,(L i).card≤ q.B ∧ z i∈oneEffectivePins (oneEndpointPrimalPins (s.rooting x)) i) ∧
    oneClaimed x g m z α L ε

def oneSecureAt (s : OneLeafMixture p n N):=
  oneSecurePin (fun x=> oneEndpointPrimalPins (s.rooting x))
    (fun x=> oneChannelPins (s.rooting x))

structure OneSketch (p : Shape) (M : ℕ) where
  c : PredictionClass
  α : Party
  r : F
  m : ∀ n,OneMarks p n (M* n)
  L : ∀ n,OneUnit p n (M* n)→ Bool→ Finset (Label p.b)
  g : Bool→ OneSeason p M
  ε : ℕ→ ℝ

def oneOutside (q : PreparationParameters) (p : Shape) (n N : ℕ):=
  ∀ E : OneUnit p n N×OneUnit p n N→ Prop,named E (bp (3*(onePreparationCover q)*(2* N:ℝ)))→
    named (E∘Prod.swap) (bp (3*(onePreparationCover q)*(2* N:ℝ)))→
    ∀ w (s : OneLeafMixture p n N) (m : Mixer p n),
      (∀ x,imagePlanRank (s.rooting x)≤ onePreparationPins q)→
      IsLaw w→ oneBySide w m (shine (2* N))→ carried w (oneFrameSide m)→
      pr (pairW w w) (fun x=> E x ∧ ¬oneSecureAt s x)≤
        0.0005* pr (pairW w w) E+edgeError (2* N)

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

def oneScreenRank (p : Shape) (K : ℕ) := (tagDegree p.g)*(2* p.h+2* p.J* K)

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

def oneIntern (q : PreparationParameters) (p : Shape) (n N : ℕ):=
  ∀ m : Mixer p n,OnePhaseReady p n N (mstep q.rank) ((2* N)/denomStep q.rank)
    q.rank q.k q.d m (tinyPhase p.g q.rank q.spJoint) coin warn
    (heatloss q.rank q.k) q.spear (bp (q.spJoint*(2* N)))

/-- The preparation schedule records only bounds already supplied by the
one-frame counting, closed-pin, phase, and injection calendars. -/
structure OnePlanted (q : PreparationParameters) (p : Shape) (M : ℕ) : Prop where
  early : OnePreparationAllows q
  hM : 1≤ M
  hg : Odd p.g
  hG : 3≤ p.g
  hJ : 1≤ p.j
  hR : 1≤ p.r
  hB : (q.B:ℝ)< bp ((p.b:ℝ)-2* p.j)
  exactRoom : 4* oneScreenRank p q.e+2* q.e* p.r< p.g* p.r
  wrap : ∀ᶠ n : ℕ in atTop,let N:=M* n;
    2* dim (OneFull p n)+3≤ N ∧ 4≤ N ∧
    (3*(onePreparationCover q):ℝ)*(2* N)≤((q.u:ℝ)-1)*(2* N) ∧
    (∀ (m : Mixer p n) (a : ImagePin (Comp p.g) (OneColumn p n) (2* N)),
      (onePinClosure p n).close a.sp=a.sp →
      pr (oneUnitRaw m N) (imagePinAgree oneCoordinateImages a)≤
        fee (2* N) ((q.ζ/6)/4) (imagePlanRank a.sp)) ∧
    oneIntern q p n N ∧ oneOutside q p n N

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

/-- Inside each pair of independently drawn leaves, every positive
compatibility probability has at least the specified mass. -/
def oneCompatibilityFloor (s : OneLeafMixture p n N) (w : Wgt (OneUnit p n N))
    (C : OneUnit p n N × OneUnit p n N → Prop) (γ : ℝ) :=
  ∀ i j : s.T,0< pr (pairW (partW w i.val) (partW w j.val)) C →
    γ≤ pr (pairW (partW w i.val) (partW w j.val)) C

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

structure OneSage (p : Shape) (n N : ℕ) where
  g : Bool→ OneAugur p N
  m : OneMarks p n N
  L : OneUnit p n N → Bool→ Finset (Label p.b)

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

def exactPredictorRows (p : Shape) (q : PreparationParameters) := 2* oneScreenRank p q.e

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

def oneGenericPostulates (o : OneOrient p n N) (g : OneAugur p N) (w : Pdual p n)
    (E : Finset (Label p.b)) (δ : ℝ):=
  ∀ s,s∉E→∀ l,pr (spins p n) (oneMismatch g w l s Flavor.full o)≤δ

def oneGenericSeems (q : PreparationParameters) (m : Mixer p n) (s : OneLeafMixture p n N)
    (x : OneUnit p n N) (g : Bool→ OneAugur p N) (z : Bool→ Profile p n)
    (L : Bool→ Finset (Label p.b)) (α : Party) (ε : ℝ):=
  (∀ i,(L i).card≤ q.B ∧ z i∈oneEffectivePins (oneEndpointPrimalPins (s.rooting x)) i) ∧
    ∀ i,oneGenericPostulates (x i) (g i) (oneYoke m x i (z i) (α i)) (L i) ε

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

def oneBoundedLinearAugurs (p : Shape) (n N : ℕ) (g : Bool→ OneAugur p N):=
  ∃ R : ℕ,8* p.g* R≤ n ∧ ∀ i,OneLinearAugur (g i) R

def oneBoundedLinearPredicts (q : PreparationParameters) (m : Mixer p n)
    (s : OneLeafMixture p n N) (w : Wgt (OneUnit p n N)) (ε : ℝ):=
  ∃ g : Bool→ OneAugur p N,oneBoundedLinearAugurs p n N g ∧
    (0.000001:ℝ)≤ pr (s.sap w) (fun x=>∃ z L α,oneGenericSeems q m s x g z L α ε)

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

abbrev OneBranch := Option (PredictionClass × Party × F × Bool)

def preparationQuota (k : ℕ) : ℝ := 1 / ((k:ℝ)+1)

variable {p : Shape} {n N M : ℕ} {q : PreparationParameters}

/-- Finite output of preparation at a single size. The rare case gives a
lower bound on positive conditional compatibility probabilities. -/
def OneBranchAt (q : PreparationParameters) (m : Mixer p n) (w : Wgt (OneUnit p n N))
    (s : OneLeafMixture p n N) (a : ℝ) : OneBranch → Prop
  | none => ¬oneBoundedLinearPredicts q m s w 0 ∧ 0.99< pr (pairW (s.sap w) (s.sap w)) (oneSecureAt s)
  | some (c,α,r,rare) => c.lit α ∧ ∃ i : OneSage p n N,
      OneAlgebraicRows i.g (exactPredictorRows p q) ∧ oneFiniteClass i.g α=c ∧
      s.within (fun x=> oneSeems q m s x i.g (i.m x) (i.L x) α 0 ∧
        glint p (i.m x)=r ∧ (c=dusk → oneExactInk m i.m x)) ∧
      let phases := oneMatchUp (fun x=> oneMarkedDelta x (i.m x)) α r c
      let law := pairW (s.sap w) (s.sap w)
      if rare then oneCompatibilityFloor s w phases a ∧ a/((2* N:ℕ):ℝ)^4≤ pr law phases ∧
          pr law (fun x=> phases x ∧ ¬oneSecureAt s x)≤0.001* pr law phases
      else a≤ pr law (fun x=> phases x ∧ oneSecureAt s x)

def OnePreparedAt (q : PreparationParameters) (m : Mixer p n)
    (w : Wgt (OneUnit p n N)) (k : ℕ) : Prop :=
  ∃ s : OneLeafMixture p n N,preparationQuota k≤ s.amount w ∧
    (oneLeafStrength s w m q.leafNew (2* q.ζ) (onePreparationPins q) ∧ s.within (oneFrameSide m)) ∧
    ∃ tag,OneBranchAt q m w s (preparationQuota k) tag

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

-- Lax793645.PreparedUnits
section
namespace Lax793645.PreparedUnits

section

open Lax793645.ConstructionData.Binary

open Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Filter PreparationParameters PredictionClass Function Finset

open scoped Topology BigOperators

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {M : ℕ} {q : PreparationParameters}
  {m : cycleM p} {s : OneRhythms p M} {w : OneTale p M} {l : Filter ℕ}

axiom one_finite_preparation (hq : OnePlanted q p M) :
    ∃ k,∀ᶠ n : ℕ in atTop,∀ (m : Mixer p n) (w : Wgt (OneUnit p n (M* n)))
      (s : OneLeafMixture p n (M* n)),OneNascent q m w → OneEntered q m w s →
      OnePreparedAt q m w k

end

end Lax793645.PreparedUnits
end
