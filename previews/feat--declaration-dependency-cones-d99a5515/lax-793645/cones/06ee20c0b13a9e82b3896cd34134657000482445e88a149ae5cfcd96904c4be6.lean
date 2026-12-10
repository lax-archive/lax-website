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

namespace Lax793645.ConstructionData.Frames.OnePaint
end Lax793645.ConstructionData.Frames.OnePaint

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

theorem char_two {V : Type*} [AddCommGroup V] [Module F V] (x : V) : x+x=0 :=
  ZModModule.add_self x

section Linear

variable {I J K L R S : Type} [Fintype I] [Fintype J]

def mpair (M : Mat I J) : Mat I J →ₗ[F] F where
  toFun A := ∑ i, ∑ j, M i j * A i j
  map_add' A B := by simp only [Matrix.add_apply,mul_add,Finset.sum_add_distrib]
  map_smul' b A := by
    simp only [Matrix.smul_apply, smul_eq_mul,RingHom.id_apply,Finset.mul_sum,mul_left_comm b]

/-- Apply frame maps to the two factors of every tensor. -/
def liftM (P : Mat K I) (Q : Mat L J) : Mat I J →ₗ[F] Mat K L where
  toFun A := P* A* Qᵀ
  map_add' A B := by rw [Matrix.mul_add,Matrix.add_mul]
  map_smul' b A := by simp only [Matrix.mul_smul, Matrix.smul_mul,RingHom.id_apply]

variable [Fintype K] [Fintype L]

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

abbrev colSp (P : Mat I J) := range P.mulVecLin

/-- A coordinate set of basis vectors of a subspace arranged as columns. -/
def pack (S : Space (Vec I)) : Mat I (Fin (dim S)) :=
  let E : Vec (Fin (dim S)) ≃ₗ[F] S := LinearEquiv.ofFinrankEq (Vec (Fin (dim S))) S (by
    rw [finrank_pi]; simp)
  LinearMap.toMatrix' (S.subtype ∘ₗ E.toLinearMap)

theorem pack_eq {S : Space (Vec I)} :
    ∃ E : Vec (Fin (dim S)) ≃ₗ[F] S, (pack S).mulVecLin = S.subtype ∘ₗ E.toLinearMap := by
  unfold pack
  refine ⟨LinearEquiv.ofFinrankEq _ _ (by rw [finrank_pi]; simp),?_⟩
  rw [← toLin'_apply']
  exact LinearEquiv.symm_apply_apply _ _

theorem pack_inj (S : Space (Vec I)) : Function.Injective (pack S).mulVec := by
  rw [← Matrix.coe_mulVecLin]
  obtain ⟨E,he⟩ := pack_eq (S:=S)
  rw [he]
  exact Subtype.val_injective.comp E.injective

theorem colSp_pack (S : Space (Vec I)) : colSp (pack S) = S := by
  obtain ⟨E,he⟩ := pack_eq (S:=S)
  rw [colSp,he,LinearMap.range_comp]
  simp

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

variable {p : Shape} {n : ℕ}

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

omit [Fintype U] in
theorem inj_fromCols {A : Mat U I} {B : Mat U J} (hA : Injective A.mulVec)
    (hB : Injective B.mulVec) (h : Disjoint (colSp A) (colSp B)) :
    Injective (fromCols A B).mulVec := by
  rw [← Matrix.coe_mulVecLin,← LinearMap.ker_eq_bot, Matrix.ker_mulVecLin_eq_bot_iff]
  intro x hx
  let a := fun i => x (Sum.inl i)
  let b := fun j => x (Sum.inr j)
  rw [fromCols_mulVec] at hx
  have he : A*ᵥa=B*ᵥb := add_right_cancel (hx.trans (char_two (B*ᵥb)).symm)
  have hi : A*ᵥa ∈ colSp A ⊓ colSp B :=
    ⟨⟨a,rfl⟩, he.symm ▸ (show B*ᵥb∈colSp B from ⟨b,rfl⟩)⟩
  rw [h.eq_bot] at hi
  have hg : A*ᵥa=0 := by simpa using hi
  have ha : a=0 := hA (hg.trans (Matrix.mulVec_zero A).symm)
  rw [he] at hg
  have hb : b=0 := hB (hg.trans (Matrix.mulVec_zero B).symm)
  funext i
  cases i
  · exact congr_fun ha _
  · exact congr_fun hb _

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

def linTensor {V : Type} [AddCommGroup V] [Module F V] (a b : V →ₗ[F] F) : V →ₗ[F] V →ₗ[F] F :=
  a.smulRight b

variable {p : Shape} {n N : ℕ}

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

theorem pack_mem_iff (v : Vec I) (S : Space (Vec I)) :
    v∈S ↔ ∃ x, pack S *ᵥ x=v := by
  change _ ↔ v∈colSp (pack S)
  rw [colSp_pack]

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

/-- Onto projection in coordinates, killing a specified disjoint subspace. -/
structure ProjData (S T : Space (Vec I)) (A : Mat I I) : Prop where
  onto (x) : A *ᵥ x ∈ S
  fixes x : x ∈ S → A *ᵥ x=x
  kills x : x∈T → A *ᵥ x=0

theorem proj_exists (S T : Space (Vec I)) (h : Disjoint S T) :
    ∃ A, ProjData S T A := by
  classical
  obtain ⟨A,hA⟩ := mat_left_inv (inj_fromCols (pack_inj S) (pack_inj T)
    (by rw [colSp_pack, colSp_pack]; exact h))
  let B := A.toRows₁
  let C := A.toRows₂
  have he : fromRows B C * fromCols (pack S) (pack T)=1 := by
    rw [show fromRows B C=A from Matrix.fromRows_toRows A,hA]
  rw [Matrix.fromRows_mul_fromCols, ← Matrix.fromBlocks_one] at he
  have hb : B* pack S=1 := congrArg Matrix.toBlocks₁₁ he
  have hg : B* pack T=0 := congrArg Matrix.toBlocks₁₂ he
  refine ⟨pack S* B,fun x => ?_,fun x hx => ?_,fun x hx => ?_⟩
  · rw [←mulVec_mulVec]
    exact (pack_mem_iff ..).mpr ⟨_,rfl⟩
  · obtain ⟨x,rfl⟩ := (pack_mem_iff ..).mp hx
    rw [←mulVec_mulVec, mulVec_mulVec _ B, hb,one_mulVec]
  · obtain ⟨x,rfl⟩ := (pack_mem_iff ..).mp hx
    rw [←mulVec_mulVec,mulVec_mulVec _ B,hg,zero_mulVec,mulVec_zero]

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

noncomputable def prj (S : Space (Vec I)) : Mat I I :=
  (proj_exists S ⊥ disjoint_bot_right).choose

variable [DecidableEq I] [DecidableEq J]

def chop (S : Space (Vec I)) := 1-prj S

abbrev Cov (p : Shape) (N : ℕ) := Place p → Space (Vec (Fin N))

def cdSign (p : Shape) {N} (S : Cov p N) (i : Bool) :=
  ∑ e : Comp p.g,dim (S (e,i))

def epoch (p : Shape) {N} (x : Ambient p N) := ∑ e : Comp p.g,(x e).rank

def erased (p : Shape) {N} (S : Cov p N) : Ambient p N →ₗ[F] Ambient p N :=
  LinearMap.pi (fun i => liftM (chop (S (i,true))) (chop (S (i,false))) ∘ₗ LinearMap.proj i)

def covered (p : Shape) {N} (S : Cov p N) (x : Ambient p N) :=
  erased p S x=0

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

def wsign (x : F) : ℝ := if x = 0 then 1 else -1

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

variable {p : Shape} {n N : ℕ}

def onePrimal (P : OneFrame p n N) : Ray p n→ₗ[F]Vec (HyperbolicIdx N) :=
  P.comp quadraticPrimalIn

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

def oneAmbientCoordinates (N : ℕ) : Vec (HyperbolicIdx N)≃ₗ[F]Vec (Fin (2* N)) :=
  LinearEquiv.funCongrLeft F F
    (finSumFinEquiv.trans (finCongr (Nat.two_mul N).symm)).symm

def oneCoordinateImages {p : Shape} {n N : ℕ} (x : OneUnit p n N) (e : Comp p.g) :
    Mat (Fin (2* N)) (OneColumn p n) :=
  LinearMap.toMatrix' ((oneAmbientCoordinates N).toLinearMap.comp
    ((oneUnitMap x e).comp (oneNominalCoordinates p n).toLinearMap))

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

def channelPitch (Δ : A→ Ambient p N) (read : A→ PhasePair p N)
    (w : Wgt A) (S R : Party) :=
  avg (pairW w w) (fun x=> wsign
    (joinPhase p (read x.1) R (Δ x.2)+joinPhase p (read x.2) S (Δ x.1)))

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

def oneSymCov {p : Shape} {N : ℕ} (C : SymCover p N) : Cov p N:=fun z=> C z.1

def oneSymCovered {p : Shape} {N : ℕ} (C : SymCover p N) (x : Ambient p N):=covered p (oneSymCov C) x

def oneTonalMix {p : Shape} {n N} (Δ : OneUnit p n N → Ambient p (2* N)) (w) :=
  ∀ S R,S ≠ 0 ∨ R ≠ 0 → |channelPitch Δ oneListens w S R|< 0.005

def oneTonalTiny {p : Shape} {n N} (Δ : OneUnit p n N → Ambient p (2* N)) (w : Wgt (OneUnit p n N)) (d : ℕ) :=
  ∃ S : SymCover p (2* N), oneCoverDimension S≤ d ∧ (∀ x,w x≠0 → oneSymCovered S (Δ x)) ∧
    ∀ i : Bool,∀ R : Party, |channelPitch Δ oneListens w (unary i) R|≤ bp (-0.24*(2* N))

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

-- Lax793645.PhaseAlternative
section
namespace Lax793645.PhaseAlternative

section

open Lax793645.ConstructionData.Binary

open Lax793645.ConstructionData.Frames

open Lax793645.ConstructionData.Binary.HadwigerCounterexample

open Matrix LinearMap Module Submodule Function Finset

open scoped BigOperators

set_option backward.isDefEq.respectTransparency false

variable {p : Shape} {n N r : ℕ}

axiom one_phase_alternative {w : Wgt (OneUnit p n N)}
    (marks : OneUnit p n N→ Bool→ Profile p n)
    {c l ψ ε L H : ℝ} {m b k d : ℕ}
    (mix : Mixer p n) (hr : OnePhaseReady p n N m b r k d mix c l ψ ε L H)
    (hw : IsLaw w)
    (hk : ∀ i o,mapW w (fun x=> x i) o≤ L* oneRaw mix N o)
    (hv : ∀ x,w x≤ H* oneUnitRaw mix N x)
    (hmarks : ∀ x,w x≠0→∀ i,marks x i∈Xspace p n)
    (hh : ∀ x,w x≠0→ oneMarkedDelta x (marks x)≠0 ∧totalRank (marks x true)≤ r)
    (hK : ∀ x,epoch p (oneMarkedDelta x (marks x))≤ r) :
    ∃ P : OneUnit p n N→ Prop,(c/2)*(l/2)≤ pr w P ∧
      (oneTonalMix (fun x=> oneMarkedDelta x (marks x)) (onW w P) ∨
        oneTonalTiny (fun x=> oneMarkedDelta x (marks x)) (onW w P) d)

end

end Lax793645.PhaseAlternative
end
