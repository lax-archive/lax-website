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

namespace Lax793645.ConstructionData.Frames.OnePaint
end Lax793645.ConstructionData.Frames.OnePaint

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

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.IsLaw
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.IsLaw

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.ProjData
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.ProjData

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.SubLaw
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.SubLaw

namespace Lax793645.ConstructionData.Frames.ImageLeafMixture.strength
end Lax793645.ConstructionData.Frames.ImageLeafMixture.strength

namespace Lax793645.ConstructionData.Frames.OneParameters.Complete
end Lax793645.ConstructionData.Frames.OneParameters.Complete

namespace Lax793645.ConstructionData.Frames.OneQuill.OneBaseSteady
end Lax793645.ConstructionData.Frames.OneQuill.OneBaseSteady

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.Flavor.keeps
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.Flavor.keeps

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.Holes.graph
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.Holes.graph

namespace Lax793645.ConstructionData.Binary.HadwigerCounterexample.PredictionClass.active
end Lax793645.ConstructionData.Binary.HadwigerCounterexample.PredictionClass.active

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

theorem mpair_outer (M : Mat I J) (x : Vec I) (y : Vec J) :
    mpair M (vecMulVec x y) = evmat M x y := by
  dsimp [mpair,evmat,mulVec,dotProduct,vecMulVec]
  simp only [Finset.mul_sum,mul_left_comm]

/-- Apply frame maps to the two factors of every tensor. -/
def liftM (P : Mat K I) (Q : Mat L J) : Mat I J →ₗ[F] Mat K L where
  toFun A := P* A* Qᵀ
  map_add' A B := by rw [Matrix.mul_add,Matrix.add_mul]
  map_smul' b A := by simp only [Matrix.mul_smul, Matrix.smul_mul,RingHom.id_apply]

theorem liftM_def (P : Mat K I) (Q : Mat L J) (A : Mat I J) :
    liftM P Q A = P* A* Qᵀ := rfl

theorem liftM_outer (P : Mat K I) (Q : Mat L J) (x : Vec I) (y : Vec J) :
    liftM P Q (vecMulVec x y) = vecMulVec (P *ᵥ x) (Q *ᵥ y) := by
  rw [liftM_def,mul_vecMulVec,vecMulVec_mul,vecMul_transpose]

variable [Fintype K] [Fintype L]

theorem mpair_liftM (P : Mat K I) (Q : Mat L J) (M : Mat K L) (A : Mat I J) :
    mpair M (liftM P Q A) = mpair (liftM Pᵀ Qᵀ M) A := by

  simp only [liftM_def, mpair, transpose_transpose, LinearMap.coe_mk,AddHom.coe_mk,
    Matrix.mul_apply, Finset.sum_mul, Finset.mul_sum, transpose_apply]

  conv_lhs =>
    arg 2
    intro k
    rw [Finset.sum_comm]
  rw [Finset.sum_comm]

  conv_rhs => rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ => ?_
  conv_lhs =>
    arg 2
    intro k
    rw [Finset.sum_comm]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun l _ => Finset.sum_congr rfl fun k _ => ?_
  ring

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

theorem rk_comp_le_right [FiniteDimensional F W] (f : V →ₗ[F] W) (g : W →ₗ[F] U) :
    rk (g ∘ₗ f) ≤ rk f := by
  dsimp only [rk]; rw [LinearMap.range_comp]
  exact Submodule.finrank_map_le _ _

end Generic

variable {I J K : Type}

variable [Fintype I] [Fintype J]

omit [Fintype I] in
theorem rank_cast (P : Mat I J) : P.rank = rk P.mulVecLin := rfl

/-- A coordinate set of basis vectors of a subspace arranged as columns. -/
def pack (S : Space (Vec I)) : Mat I (Fin (dim S)) :=
  let E : Vec (Fin (dim S)) ≃ₗ[F] S := LinearEquiv.ofFinrankEq (Vec (Fin (dim S))) S (by
    rw [finrank_pi]; simp)
  LinearMap.toMatrix' (S.subtype ∘ₗ E.toLinearMap)

omit [Fintype I] in
theorem toMat_map [DecidableEq J] (f : Vec J →ₗ[F] Vec I) :
    (LinearMap.toMatrix' f).mulVecLin = f := by
  rw [← toLin'_apply']; exact LinearEquiv.symm_apply_apply _ _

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

variable (p : Shape)

variable {n : ℕ}

variable {p}

/-- Cut profiles in the direct sum over unordered components. -/
abbrev Profile (p : Shape) (n : ℕ) := Comp p.g → Moment p n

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

theorem pullM_def {I J V U : Type} [Fintype V] [Fintype U] (P : Mat V I)
    (Q : Mat U J) (M : Mat V U) : pullM P Q M=Pᵀ* M* Q := rfl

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

section Basic

variable [Fintype α] {w v f g : Wgt α} {p q : α → Prop}

end Basic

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

theorem evmat_pull (P : Mat K I) (Q : Mat L J) (A : Mat K L) (x : Vec I) (y : Vec J) :
    evmat (pullM P Q A) x y=evmat A (P *ᵥ x) (Q *ᵥ y) := by
  rw [←mpair_outer,←mpair_outer,← liftM_outer,mpair_liftM]; rfl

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

abbrev AtomKey {p : Shape} (l : Tag p.g) (N : ℕ) := TagStar l → Bool → Vec (Fin N)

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

end Flavor

abbrev Knobs (g n : ℕ) := Block g → Vec (Fin n)

abbrev ProbeIdx (g : ℕ) := (Tag g × Tag g)⊕Unit

abbrev Digest (g : ℕ) := Vec (ProbeIdx g)

namespace Digest

variable (q : Digest g)

end Digest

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

def ownOne (p : Shape) {N : ℕ} (l : Tag p.g) (q : F) (x : AtomKey (p:=p) l N) :=
  ∀ i,dotProduct (x i true) (x i false) = q

def lawOmega (p : Shape) (N : ℕ) (l : Tag p.g) (q : F) :
    Wgt (AtomKey (p:=p) l N) := unifOn (ownOne p l q)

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

abbrev View (d e : ℕ) := F × Par d × Par e

abbrev Question (d e : ℕ) := F × F × Cell d × Cell e

variable {d e : ℕ}

def view (d e : ℕ) : Signal d e→ₗ[F] View d e where
  toFun x := (x.1,x.2.1.1,x.2.2.1)
  map_add' _ _ := rfl
  map_smul' _ _ := rfl

def testV (d e : ℕ) : View d e →ₗ[F] Question d e where
  toFun x := (x.1,x.2.1.1 + x.2.2.1,x.2.1.2,x.2.2.2)
  map_add' _ _ := Prod.ext rfl (Prod.ext (add_add_add_comm ..) rfl)
  map_smul' _ _ := Prod.ext rfl (Prod.ext (mul_add _ _ _).symm rfl)

def want (d e : ℕ) := testV d e ∘ₗ view d e

def couple (d : ℕ) : Whole d→ₗ[F] F where
  toFun x := x.1.1+x.2
  map_add' _ _ := add_add_add_comm ..
  map_smul' a _ := (mul_add a _ _).symm

abbrev Rates := Nodes→ ℕ

abbrev Suite (A B : Rates) (i : Grid) := Signal (A i.1) (B i.2)

abbrev LedgerS (A B : Rates) (i : Grid) := Question (A i.1) (B i.2)

abbrev Cabinet (A B : Rates) := ∀ i, LedgerS A B i

abbrev Quota := Vec Nodes

abbrev Court (A B : Rates) := Cabinet A B × Quota × Quota

abbrev StatusSp (A B : Rates) := ∀ i,Space (Suite A B i)

variable {A B : Rates}

def separate (A B : Rates) (i : Grid) :
    Suite A B i →ₗ[F] Court A B :=
  (LinearMap.single F (LedgerS A B) i ∘ₗ want _ _).prod
    ((LinearMap.single F (fun _ : Bool=> F) i.2 ∘ₗ
      (couple (A i.1) ∘ₗ LinearMap.fst F _ _ ∘ₗ LinearMap.snd F _ _)).prod
     (LinearMap.single F (fun _ : Bool=> F) i.1 ∘ₗ
      (couple (B i.2) ∘ₗ LinearMap.snd F _ _ ∘ₗ LinearMap.snd F _ _)))

def speak (A B : Rates) :
    (∀ i,Suite A B i) →ₗ[F] Court A B := ∑ i:Grid,separate A B i ∘ₗ LinearMap.proj i

def scorecard (V : StatusSp A B) (T : Cabinet A B) :=
  ∃ v : ∀ i,Suite A B i,(∀ i,v i∈V i) ∧ speak A B v=(T,0)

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

def firstBit (α : Party) (i : Bool) := 1+α i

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

abbrev Pulsar (p:Shape) (r:ℕ):= Tag p.g → F → Fin r→ F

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

theorem hyperbolic_matrix_apply (h : ℕ) (v : HyperbolicIdx h→ QField) :
    (hyperbolicMatrix h).toQuadraticForm' v=
      hyperbolicQuadratic h (hyperbolicCoordinates h v) := by
  change Matrix.toBilin' (hyperbolicMatrix h) v v=_
  rw [Matrix.toBilin'_apply',hyperbolic_apply]
  change dotProduct v (hyperbolicMatrix h*ᵥv)=dotProduct (v∘Sum.inl) (v∘Sum.inr)
  simp only [hyperbolicMatrix,Matrix.fromBlocks_mulVec,Matrix.zero_mulVec,
    Matrix.one_mulVec,zero_add,add_zero]
  rw [show v=Sum.elim (v∘Sum.inl) (v∘Sum.inr) from by ext i; cases i <;> rfl]
  simp only [sumElim_dotProduct_sumElim,dotProduct_zero,add_zero]
  rfl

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

/-- The ordered product of two polar channel evaluations. Its matrix is
used only as a representative of a quadratic functional. -/
def quadraticChannelBilin (q : QuadraticForm F (Vec A))
    (X Y : J→ Vec A) : LinearMap.BilinForm F (Vec A) :=
  ∑ j,(q.polarBilin (X j)).smulRight (q.polarBilin (Y j))

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix

noncomputable section

set_option backward.isDefEq.respectTransparency false

theorem matrix_quadratic_comp {I A : Type} [Fintype I] [Fintype A]
    [DecidableEq I] [DecidableEq A] (E : Mat A A) (P : Vec I→ₗ[F]Vec A) :
    E.toQuadraticForm'.comp P=
      (pullM (LinearMap.toMatrix' P) (LinearMap.toMatrix' P) E).toQuadraticForm' := by
  apply QuadraticMap.ext
  intro x
  change Matrix.toBilin' E (P x) (P x)=
    Matrix.toBilin' (pullM (LinearMap.toMatrix' P) (LinearMap.toMatrix' P) E) x x
  simp only [Matrix.toBilin'_apply']
  simpa only [evmat,LinearMap.toMatrix'_mulVec] using
    (evmat_pull (LinearMap.toMatrix' P) (LinearMap.toMatrix' P) E x x).symm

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

/-- A hyperbolic channel map of small image has an ordered quadratic
matrix representative of at most the same rank. -/
theorem hyperbolic_matrix_representative (h : ℕ) (g : Vec I→ₗ[F]Hyperbolic h) :
    ∃ M : Mat I I,(∀ v,M.toQuadraticForm' v=hyperbolicQuadratic h (g v)) ∧
      M.rank≤ rk g := by
  let L:=(hyperbolicCoordinates h).symm.toLinearMap.comp g
  let A:=LinearMap.toMatrix' L
  refine ⟨pullM A A (hyperbolicMatrix h),?_,?_⟩
  · intro v
    rw [←matrix_quadratic_comp,QuadraticMap.comp_apply,hyperbolic_matrix_apply]
    exact congrArg (hyperbolicQuadratic h) ((hyperbolicCoordinates h).apply_symm_apply (g v))
  · rw [pullM_def]
    exact (Matrix.rank_mul_le_right ..).trans (by
      change A.rank≤ rk g
      rw [rank_cast,toMat_map]
      exact rk_comp_le_right g (hyperbolicCoordinates h).symm.toLinearMap)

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

abbrev JointRay (p : Shape) (n : ℕ) := Vec (Row p n×Bool)

abbrev JointMoment (p : Shape) (n : ℕ) := Mat (Row p n×Bool) (Row p n×Bool)

abbrev JointProfile (p : Shape) (n : ℕ) := Comp p.g→ JointMoment p n

def jointCutEmbed {p : Shape} {n : ℕ} (x : Bool→ Profile p n) : JointProfile p n :=
  fun e=> blockDiagonal (fun i=> x i e)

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

variable {p : Shape} {n N : ℕ}

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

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

def jointCutMap : (Bool→ Profile p n)→ₗ[F]JointProfile p n where
  toFun:=jointCutEmbed
  map_add' x y:=by
    funext e
    exact Matrix.blockDiagonal_add _ _
  map_smul' c x:=by
    funext e
    exact Matrix.blockDiagonal_smul c _

def jointEndpointMap (i : Bool) : Profile p n→ₗ[F]JointProfile p n :=
  jointCutMap.comp (LinearMap.single F (fun _ : Bool=> Profile p n) i)

def jointMatrixFunctional (M : JointProfile p n) : JointProfile p n→ₗ[F]F :=
  ∑ e,(mpair (M e)).comp (LinearMap.proj e)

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

instance oneBlockSlotsDecidable (p : Shape) (n : ℕ) (b : OneBlock) : DecidableEq (oneBlockSlots p n b) := by
  cases b <;> dsimp only [oneBlockSlots] <;> infer_instance

abbrev OneColumn (p : Shape) (n : ℕ) := Σ b : OneBlock,oneBlockSlots p n b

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

def oneChannelIn (p : Shape) (n : ℕ) : Vec (HyperbolicIdx p.h)→ₗ[F]OneFull p n:=
  (LinearMap.inr F _ _).comp (hyperbolicCoordinates p.h).toLinearMap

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

abbrev OneAtomKey (l : Tag p.g) (N : ℕ):=TagStar l→ Vec (HyperbolicIdx N)

abbrev OneAugur (p : Shape) (N : ℕ):=∀ l : Tag p.g,F→ OneAtomKey l N→ F

def OneLinearAugur (g : OneAugur p N) (R : ℕ):=∀ l,HasLinearCells (g l) R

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

/-- A coordinate equivalence, not a pair of independently sampled frames. -/
def oneAtomSplit (l : Tag p.g) (N : ℕ) : OneAtomKey l N≃AtomKey l N where
  toFun x e b a:=x e (if b then Sum.inl a else Sum.inr a)
  invFun x e:=Sum.elim (x e true) (x e false)
  left_inv x:=by funext e a; cases a <;> rfl
  right_inv x:=by funext e b a; cases b <;> rfl

def oneLawOmega (p : Shape) (N : ℕ) (l : Tag p.g) (q : F) : Wgt (OneAtomKey l N):=
  mapW (lawOmega p N l q) (oneAtomSplit l N).symm

end

end Lax793645.ConstructionData.Frames

end

section

namespace Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix Submodule

noncomputable section

set_option backward.isDefEq.respectTransparency false

def channelQuadraticMatrix {D : Type} [Fintype D] [DecidableEq D] (h : ℕ) (g : Vec D→ₗ[F]Hyperbolic h) : Mat D D:=
  Classical.choose (hyperbolic_matrix_representative h g)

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

def oneTableOfCross (Q : OneCross p n) (e : Comp p.g) :
    LinearMap.BilinForm F (OneUnitFull p n):=
  (Q e).toBilin'.compl₁₂ (oneNominalCoordinates p n).symm.toLinearMap
    (oneNominalCoordinates p n).symm.toLinearMap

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

def oneWisp (p : Shape) (Y : OneSilhouette p N r) : Terrain p r:=
  fun l q=> mapW (oneLawOmega p N l q) (Y l q)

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

def oneContract (T : OneCross p n) (i j : Bool) : Profile p n→ₗ[F]F:=
  (jointMatrixFunctional (fun e=> channelQuadraticMatrix p.h
    (unitLeftChannels p.h (oneTableOfCross T e) j))).comp (jointEndpointMap i)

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

def oneTargetMark (v : Charts p n d) (T : OneCross p n) (i j : Bool) : Cell (d i):=
  roll (v i) (oneContract T i j+role p n)

def oneHailing (v : Charts p n d) (w : Charts p n e) (T : OneCross p n) : Cabinet d e:=
  fun i=>(1,1,oneTargetMark v T i.1 i.2,oneTargetMark w (fun e=>(T e)ᵀ) i.2 i.1)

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

abbrev PredictedTriple := F × F × F

def predictedGenerator (α β : F) (X : Cell d) (Y : Cell e)
    (r : PredictedTriple) (u : Par d) (v : Par e) : Signal d e :=
  (r.1,(u,dotProduct X u.2+α* u.1+r.2.1),(v,dotProduct Y v.2+β* v.1+r.2.2))

def predictedSpan (α β : F) (X : Cell d) (Y : Cell e) (R : Set PredictedTriple) :
    Space (Signal d e) :=
  Submodule.span F {s | ∃ r ∈ R, ∃ u v, s=predictedGenerator α β X Y r u v}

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

def retainedPatterns (u : Terrain p r) (f : Bool → Pulsar p r) (η : ℝ)
    (i : Grid) : Set PredictedTriple :=
  {v | ∃ (l : Tag p.g) (k : Fin r), η ≤ u l v.1 k ∧
    v.2.1=f i.1 l v.1 k ∧ v.2.2=f i.2 l v.1 k}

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

def predictorCellCount : ℕ := Fintype.card (F×F)

def predictorPulse (c : PredictionClass) : Bool → Pulsar p predictorCellCount :=
  fun i _ _ k => if c=dusk then 0 else if i then
    ((Fintype.equivFin (F×F)).symm k).1 else ((Fintype.equivFin (F×F)).symm k).2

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

def onePreparedPredictor (c:PredictionClass) (g:Bool→ OneAugur p N):Bool→ OneAugur p N:=
  if c=dusk then 0 else g

def onePredictorPartition (c:PredictionClass) (g:Bool→ OneAugur p N):
    OneSilhouette p N predictorCellCount:=
  fun l q k=> Fintype.equivFin (F×F)
    (onePreparedPredictor c g true l q k,onePreparedPredictor c g false l q k)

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

def oneCoordSpec (m:OneUnit p n N→ Bool→ Profile p n) (o:OneUnit p n N)
    (s:Charts p n A) (g:∀ i,Cell (A i)):=∀ i,s i (g i)=m o i

def oneCardTone (m:OneUnit p n N→ Bool→ Profile p n) (x:OneUnit p n N)
    (T:OneCross p n) (j:Bool):F:=∑ i:Bool,oneContract T i j (m x i)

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

-- Lax793645.PredictedScalarSystem
section
namespace Lax793645.PredictedScalarSystem

section

open Lax793645.ConstructionData.Binary

open Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open StatusAnalysis StatusAnalysis.DualAnalysis PredictionClass

open Finset Matrix Function

open scoped BigOperators Classical

set_option backward.isDefEq.respectTransparency false

variable {p:Shape} {n N r:ℕ} {A B:Rates}

axiom one_attained_scalar_soluble (g : Bool→ OneAugur p N) (α : Party)
    (c : PredictionClass) (hc : oneFiniteClass g α=c) {R : ℕ} (hrows : OneAlgebraicRows g R)
    (X : ∀ i,Cell (A i)) (Z : ∀ i,Cell (B i)) (η : ℝ)
    (hmass : ∀ l q x, η≤ oneWisp p (onePredictorPartition c g) l q
      (onePredictorPartition c g l q x))
    (m : OneUnit p n N→ Bool→ Profile p n)
    (x y : OneUnit p n N) (T : OneCross p n) (s : Charts p n A) (t : Charts p n B)
    (hx : oneCoordSpec m x s X) (hy : oneCoordSpec m y t Z) (hg : 3≤ p.g)
    (he : glint p (m x)=glint p (m y))
    (hcompat : c.compatible α (glint p (m x)) (oneCardTone m x T,
      oneCardTone m y (fun e=>(T e)ᵀ))) :
    scorecard (fun i => predictedSpan (α i.1) (α i.2) (X i.1) (Z i.2)
      (retainedPatterns (oneWisp p (onePredictorPartition c g)) (predictorPulse c) η i))
      (oneHailing s t T)

end

end Lax793645.PredictedScalarSystem
end
