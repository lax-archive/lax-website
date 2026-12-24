-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Field.Rat
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Data.Fin.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Pairwise
import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Sort
import Mathlib.Data.Fintype.Basic
import Mathlib.Data.Int.Interval
import Mathlib.Data.List.Dedup
import Mathlib.Data.List.Lex
import Mathlib.Data.Nat.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Rat.Cast.Order
import Mathlib.Data.Rat.Floor
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Relation
import Mathlib.Order.Interval.Set.Disjoint
import Mathlib.Topology.Instances.Real.Lemmas
import Mathlib.Topology.Order.DenselyOrdered

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive T where
  | z
  | p (a b : T)
  deriving DecidableEq, Repr

def bits : T → List Bool
  | .z => [false]
  | .p a b => true :: (bits a ++ bits b)

def flag (b : Bool) : T := if b then .p .z .z else .z

end Lax610153.BitTree
end

-- Lax610153.BitStacks
section
namespace Lax610153.BitStacks

open Lax610153.BitTree

inductive Stack where
  | main
  | left
  | right
  | count
  deriving DecidableEq, Repr

abbrev Config := Stack → List Bool

def mkStackConfig (main left right count : List Bool) : Config
  | .main => main
  | .left => left
  | .right => right
  | .count => count

def initial (x : List Bool) : Config := mkStackConfig x [] [] []

def Config.set (s : Config) (r : Stack) (x : List Bool) : Config :=
  fun q => if q = r then x else s q

inductive Test where
  | nonempty
  | topTrue
  deriving DecidableEq, Repr

def Test.check (test : Test) : List Bool → Bool
  | [] => false
  | b :: _ => match test with
    | .nonempty => true
    | .topTrue => b

inductive Code where
  | skip
  | push (r : Stack) (b : Bool)
  | pop (r : Stack)
  | seq (first next : Code)
  | branch (r : Stack) (test : Test) (yes no : Code)
  | iterate (body : Code) (r : Stack) (test : Test) (next : Code)
  deriving Repr

/-- An iteration executes its body, tests a stack, and on success executes
the continuation before repeating. An empty pop has no execution. -/
inductive Runs : Code → Config → Config → ℕ → Prop where
  | skip (s : Config) : Runs .skip s s 0
  | push (s : Config) (r : Stack) (b : Bool) :
      Runs (.push r b) s (s.set r (b :: s r)) 1
  | pop {s : Config} {r : Stack} {b : Bool} {rest : List Bool} (h : s r = b :: rest) :
      Runs (.pop r) s (s.set r rest) 1
  | seq {first next : Code} {s mid out : Config} {i j : ℕ} :
      Runs first s mid i → Runs next mid out j → Runs (.seq first next) s out (i+j)
  | yes {r : Stack} {test : Test} {yes no : Code} {s out : Config} {i : ℕ} :
      test.check (s r) = true → Runs yes s out i → Runs (.branch r test yes no) s out (i+1)
  | no {r : Stack} {test : Test} {yes no : Code} {s out : Config} {i : ℕ} :
      test.check (s r) = false → Runs no s out i → Runs (.branch r test yes no) s out (i+1)
  | stop {body next : Code} {r : Stack} {test : Test} {s out : Config} {i : ℕ} :
      Runs body s out i → test.check (out r) = false → Runs (.iterate body r test next) s out (i+1)
  | more {body next : Code} {r : Stack} {test : Test} {s mid step out : Config} {i j k : ℕ} :
      Runs body s mid i → test.check (mid r) = true → Runs next mid step j →
      Runs (.iterate body r test next) step out k → Runs (.iterate body r test next) s out (i+j+k+1)

end Lax610153.BitStacks

namespace Lax610153.BitStacks

end Lax610153.BitStacks
end

-- Lax610153.Computing
section
namespace Lax610153.Computing

open Lax610153.BitTree

class Data (A : Type) where
  Rep : A → T → Prop

export Data (Rep)

def unary : ℕ → T
  | 0 => .z
  | n+1 => .p .z (unary n)

instance (n : ℕ) : Data (Fin n) := ⟨fun i t => unary i.val = t⟩

def binary (n : ℕ) : T :=
  if h : n = 0 then .z
  else .p (flag (decide (n%2=1))) (binary (n/2))
termination_by n
decreasing_by exact Nat.div_lt_self (Nat.pos_of_ne_zero h) (by decide)

def seqCode {A : Type} [Data A] : List A → T → Prop
  | [], t => t = .z
  | a::l, t => ∃ x y, Rep a x ∧ seqCode l y ∧ t = .p x y

instance {A : Type} [Data A] : Data (Finset A) :=
  ⟨fun S t => ∃ l : List A, l.Nodup ∧ (∀ a, a ∈ l ↔ a ∈ S) ∧ seqCode l t⟩

variable {I J : Type} {A : I → Type} [∀ i, Data (A i)]

end Lax610153.Computing

namespace Lax610153.Computing

open Lax610153.BitTree

end Lax610153.Computing

namespace Lax610153.Computing

end Lax610153.Computing
end

-- Lax610153.CodeLength
section
namespace Lax610153.CodeLength

open Lax610153.BitTree Lax610153.Computing

class Width (A : Type) where
  len : A → ℕ

export Width (len)

end Lax610153.CodeLength
end

-- Lax610153.Ranking
section
namespace Lax610153.Ranking

abbrev Key := ℚ ×ₗ (ℕ ×ₗ ℕ)

def startKey (allowTouch : Bool) (x : ℚ) (id : ℕ) : Key :=
  toLex (x, toLex ((if allowTouch then 1 else 0), id))

def endKey (allowTouch : Bool) (x : ℚ) (id : ℕ) : Key :=
  toLex (x, toLex ((if allowTouch then 0 else 1), id))

/-- Zero-based rank in a finite ordered set. -/
def rank {α : Type*} [LinearOrder α] (s : Finset α) (a : α) : ℕ :=
  (s.filter (fun x => x < a)).card

structure Interval (α : Type*) where
  lo : α
  hi : α

structure Box (α : Type*) where
  x : Interval α
  y : Interval α

def axisKeys {n : ℕ} (a : Bool) (p : Fin n → Interval ℚ) : Finset Key :=
  (Finset.univ.image fun i : Fin n => startKey a (p i).lo i.val) ∪
  (Finset.univ.image fun i : Fin n => endKey a (p i).hi i.val)

def rankAxis {n : ℕ} (a : Bool) (p : Fin n → Interval ℚ) (i : Fin n) : Interval ℕ :=
  ⟨rank (axisKeys a p) (startKey a (p i).lo i.val),
   rank (axisKeys a p) (endKey a (p i).hi i.val)⟩

def rankBox {n : ℕ} (a : Bool) (R : Fin n → Box ℚ) (i : Fin n) : Box ℕ :=
  ⟨rankAxis a (fun j => (R j).x) i, rankAxis a (fun j => (R j).y) i⟩

def separatedBy {α : Type*} (before : α → α → Prop) (A B : Box α) : Prop :=
  before A.x.hi B.x.lo ∨ before B.x.hi A.x.lo ∨
  before A.y.hi B.y.lo ∨ before B.y.hi A.y.lo

end Lax610153.Ranking
end

-- Lax610153.CappedWidth
section
namespace Lax610153.CappedWidth

/-- Multiply with both inputs and the result bounded by the cap. -/
def cappedMul (cap a b : ℕ) : ℕ :=
  min cap (min cap a * min cap b)

/-- Repeated squaring with saturation after every product. -/
def cappedPow (cap base exponent : ℕ) : ℕ :=
  if zero : exponent = 0 then min cap 1
  else
    let half := cappedPow cap base (exponent / 2)
    let square := cappedMul cap half half
    if exponent % 2 = 0 then square else cappedMul cap square base
termination_by exponent
decreasing_by exact Nat.div_lt_self (Nat.pos_of_ne_zero zero) (by decide)

/-- Evaluate the manuscript's width up to the cap `n+1`. In the first
power the exponent is exact. In the final power of two the saturated
exponent suffices. -/
def cappedWidth (n k : ℕ) : ℕ :=
  let cap := n+1
  let denominator := 64*k
  let m := 16*denominator
  let s := cappedMul cap 40 denominator
  let K := cappedPow cap (cappedMul cap 20 (cappedMul cap (cappedMul cap s s) s)) m
  let C := cappedPow cap (cappedMul cap (cappedMul cap m s) K) 128
  let a := cappedMul cap (cappedMul cap 8 (cappedMul cap C C)) denominator
  cappedPow cap 2 (cappedMul cap 130 a)

end Lax610153.CappedWidth
end

-- Lax263307.WeightedIndependentSet
section
namespace Lax263307.WeightedIndependentSet

/-- Total weight of a vertex set. -/
def weight {n : ℕ} (w : Fin n → ℚ) (I : Finset (Fin n)) : ℚ :=
  ∑ v ∈ I, w v

end Lax263307.WeightedIndependentSet
end

-- Lax610153.Definitions
section
namespace Lax610153.Definitions

open Lax610153.Ranking

abbrev Family (n : ℕ) := Finset (Fin n)

abbrev Point := ℝ × ℝ

abbrev Region := Set Point

def proper {α : Type} [LT α] (B : Box α) : Prop :=
  B.x.lo < B.x.hi ∧ B.y.lo < B.y.hi

def occupied (touch : Bool) (B : Box ℚ) : Region :=
  if touch then Set.Ioo (B.x.lo : ℝ) B.x.hi ×ˢ Set.Ioo (B.y.lo : ℝ) B.y.hi
  else Set.Icc (B.x.lo : ℝ) B.x.hi ×ˢ Set.Icc (B.y.lo : ℝ) B.y.hi

variable {n : ℕ}

def Independent (touch : Bool) (R : Fin n → Box ℚ) (S : Family n) : Prop :=
  (S : Set (Fin n)).PairwiseDisjoint (fun i => occupied touch (R i))

def graph (B : Fin n → Box ℕ) : SimpleGraph (Fin n) where
  Adj i j := i ≠ j ∧ ¬ separatedBy (· < ·) (B i) (B j)
  symm := ⟨by
    intro i j h
    refine ⟨h.1.symm, fun h' => h.2 ?_⟩
    rcases h' with h' | h' | h' | h'
    · exact Or.inr (Or.inl h')
    · exact Or.inl h'
    · exact Or.inr (Or.inr (Or.inr h'))
    · exact Or.inr (Or.inr (Or.inl h'))⟩
  loopless := ⟨fun _ h => h.1 rfl⟩

instance (B : Fin n → Box ℕ) : DecidableRel (graph B).Adj := by
  intro i j
  change Decidable (i ≠ j ∧ ¬ separatedBy (· < ·) (B i) (B j))
  unfold separatedBy
  infer_instance

end Lax610153.Definitions
end

-- Lax610153.DynamicProgram
section
namespace Lax610153.DynamicProgram

open Lax610153.Definitions Lax263307.WeightedIndependentSet

abbrev Descriptions (n : ℕ) := Finset (Family n × ℕ)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def states : Finset (Family n) := (D.image Prod.fst).filter (· ≠ ∅)

def costs (X : Family n) : Finset ℕ := (D.filter (fun p => p.1 = X)).image Prod.snd

def cost (X : Family n) : ℕ :=
  if h : (costs D X).Nonempty then (costs D X).min' h else 0

def Compatible (X Y : Family n) : Prop :=
  Disjoint X Y ∧ ∀ i ∈ X, ∀ j ∈ Y, ¬ G.Adj i j

instance : DecidableRel (Compatible G) := by
  intro X Y
  unfold Compatible
  infer_instance

def Admissible (X : Family n) (C : Finset (Family n)) : Prop :=
  C.Nonempty ∧ (∀ Y ∈ C, Y ⊂ X) ∧ (C : Set (Family n)).Pairwise (Compatible G) ∧
  (∑ Y ∈ C, cost D Y) ≤ W

instance (X : Family n) : DecidablePred (Admissible D W G X) := by
  intro C
  unfold Admissible
  infer_instance

/-- Use the sorted indices to break ties deterministically. -/
def key (S : Family n) : ℚ ×ₗ List (Fin n) := toLex (weight w S, S.sort (· ≤ ·))

def best (F : Finset (Family n)) : Family n :=
  if h : F.Nonempty then (ofLex ((F.image (key w)).max' (h.image _))).2.toFinset else ∅

def exhaustive : Family n :=
  best w (Finset.univ.powerset.filter fun S : Family n => G.IsIndepSet S)

end Lax610153.DynamicProgram
end

-- Lax610153.Regions
section
namespace Lax610153.Regions
end Lax610153.Regions
end

-- Lax610153.Dissection
section
namespace Lax610153.Dissection

open Lax610153.Ranking Lax610153.Definitions Lax610153.Regions

open Lax610153.DynamicProgram Lax263307.WeightedIndependentSet

variable {n : ℕ} (B : Fin n → Box ℕ) (W : ℕ)

/-- Section 3's explicit choice, for accuracy 1/k and ρ = 1/(64k). -/
def width (k : ℕ) : ℕ :=
  let m := 16 * (64 * k)
  let s := 40 * (64 * k)
  let K := (20 * s^3)^m
  let C := (m * s * K)^128
  let a := 8 * C^2 * (64 * k)
  2^(130 * a)

end Lax610153.Dissection
end

-- Lax610153.CellGrid
section
namespace Lax610153.CellGrid

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking

abbrev Site := ℤ × ℤ

end Lax610153.CellGrid
end

-- Lax610153.GridIndex
section
namespace Lax610153.GridIndex
end Lax610153.GridIndex
end

-- Lax610153.PlaneNet
section
noncomputable section

namespace Lax610153.PlaneNet

open Lax610153.CellGrid Lax610153.GridIndex Lax610153.Definitions

open scoped Classical

def west (p : Site) : Site := (p.1-1,p.2)

def south (p : Site) : Site := (p.1,p.2-1)

end Lax610153.PlaneNet
end

-- Lax610153.GridDescriptions
section
namespace Lax610153.GridDescriptions

open Lax610153.Definitions Lax610153.Regions Lax610153.Ranking Lax610153.CellGrid

open Lax610153.PlaneNet Lax610153.DynamicProgram

def scale (n : ℕ) : ℤ := (n:ℤ)+1

def lower (n : ℕ) : ℤ := -(scale n)

def upper (n : ℕ) : ℤ := (2*n:ℤ)*scale n

def block (a b : ℤ) : Finset ℤ :=
  (Finset.range (b+1-a).toNat).image fun j : ℕ => a+(j:ℤ)

def cells (n : ℕ) : Finset Site :=
  (block (lower n) (upper n-1)).product (block (lower n) (upper n-1))

def nodes (n : ℕ) : Finset Site :=
  (block (lower n) (upper n)).product (block (lower n) (upper n))

def bit (U : Finset Site) (p : Site) : ℤ := if p ∈ U then 1 else 0

def change (U : Finset Site) (p : Site) : ℤ :=
  (bit U p - bit U (west p)) - (bit U (south p) - bit U (west (south p)))

def count (n : ℕ) (U : Finset Site) : ℕ :=
  ∑ p ∈ nodes n, (change U p).natAbs

def halo (n : ℕ) (R : Box ℕ) : Finset Site :=
  (block ((R.x.lo:ℤ)*scale n-1) ((R.x.hi:ℤ)*scale n)).product
    (block ((R.y.lo:ℤ)*scale n-1) ((R.y.hi:ℤ)*scale n))

def contained {n : ℕ} (R : Fin n → Box ℕ) (U : Finset Site) : Family n :=
  Finset.univ.filter fun i => halo n (R i) ⊆ U

abbrev Code := Finset (Site × ℤ)

def alphabet (n : ℕ) : Code := (nodes n).product (block (-2:ℤ) 2)

def decode (n : ℕ) (D : Code) : Finset Site :=
  (cells n).filter fun p => (∑ e ∈ D, if e.1 ≤ p then e.2 else 0) = 1

def codes (n : ℕ) : ℕ → Finset Code
  | 0 => {∅}
  | j+1 => insert ∅ ((alphabet n).biUnion fun e => (codes n j).image (insert e))

def describe {n : ℕ} (R : Fin n → Box ℕ) (D : Code) : Family n × ℕ :=
  let U := decode n D
  (contained R U, count n U)

def atCost {n : ℕ} (R : Fin n → Box ℕ) (j : ℕ) : Descriptions n :=
  ((codes n j).image (describe R)).filter fun e => e.1 ≠ ∅ ∧ e.2 = j

def enumerate {n : ℕ} (R : Fin n → Box ℕ) (W : ℕ) : Descriptions n :=
  (Finset.range (W+1)).biUnion (atCost R)

end Lax610153.GridDescriptions
end

-- Lax610153.Tabulation
section
namespace Lax610153.Tabulation

open Finset Lax610153.Definitions Lax610153.DynamicProgram

abbrev Table (n : ℕ) := Finset (Family n × Family n)

variable {n : ℕ} (D : Descriptions n) (W : ℕ) (G : SimpleGraph (Fin n))
  [DecidableRel G.Adj] (w : Fin n → ℚ)

def generate : ℕ → ℕ → Finset (Finset (Family n))
  | 0, _ => {∅}
  | k+1, B => insert ∅ (((states D).filter (fun Y => cost D Y ≤ B)).biUnion fun Y =>
      (generate k (B - cost D Y)).image (fun C => insert Y C))

def lookup (T : Table n) (Y : Family n) : Family n :=
  (T.filter (fun p => p.1 = Y)).biUnion Prod.snd

def entry (T : Table n) (X : Family n) : Family n :=
  let children := (generate D (states D).card W).filter (Admissible D W G X)
  best w (X.image (fun i => {i}) ∪ children.image (fun C => C.biUnion (lookup T)))

def table : ℕ → Table n
  | 0 => ∅
  | k+1 =>
    let T := table k
    T ∪ ((states D).filter (fun X => X.card = k+1)).image
      (fun X => (X, entry D W G w T X))

/-- The executable entry point given finite descriptions. -/
def run : Family n :=
  if n < W then exhaustive G w else entry D W G w (table D W G w (n-1)) univ

end Lax610153.Tabulation
end

-- Lax610153.Algorithm
section
namespace Lax610153.Algorithm

open Lax610153.Definitions Lax610153.Ranking Lax610153.GridDescriptions

open Lax610153.CappedWidth Lax610153.DynamicProgram Lax610153.Tabulation

def rectangles {n : ℕ} (k : ℕ) (touch : Bool) (B : Fin n → Box ℚ)
    (v : Fin n → ℚ) : Family n :=
  let R := rankBox touch B
  let W := cappedWidth n k
  if n < W then exhaustive (graph R) v else run (enumerate R W) W (graph R) v

/-- Rational accuracy is rounded up in the reciprocal. -/
def approximate {n : ℕ} (ε : ℚ) (touch : Bool) (B : Fin n → Box ℚ)
    (v : Fin n → ℚ) : Family n :=
  rectangles (max 1 ⌈1 / ε⌉₊) touch B v

end Lax610153.Algorithm
end

-- Lax610153.WeightedAlgorithm
section
namespace Lax610153.WeightedAlgorithm

open Lax610153.Definitions Lax610153.Ranking Lax610153.Algorithm

def commonDen {n : ℕ} (v : Fin n → ℚ) : ℕ := ∏ i, (v i).den

def integral {n : ℕ} (v : Fin n → ℚ) : Vector ℤ n :=
  let M : ℚ := commonDen v
  Vector.ofFn fun i => (M * v i).num

def cleared {n : ℕ} (v : Fin n → ℚ) : Fin n → ℚ :=
  let u := integral v
  fun i => (u.get i : ℚ)

/-- Return a set of input indices. True allows boundary contact. -/
def independentSet {n : ℕ} (ε : ℚ) (touch : Bool) (B : Fin n → Box ℚ)
    (v : Fin n → ℚ) : Family n :=
  approximate ε touch B (cleared v)

end Lax610153.WeightedAlgorithm
end

-- Lax610153.BinaryTime
section
namespace Lax610153.BinaryTime

open Lax610153.BitTree Lax610153.Computing Lax610153.Ranking

def encodeRat (x : ℚ) : T :=
  .p (flag (decide (x.num < 0))) (.p (binary x.num.natAbs) (binary x.den))

def encodeBox (b : Box ℚ) : T :=
  .p (encodeRat b.x.lo) (.p (encodeRat b.x.hi) (.p (encodeRat b.y.lo) (encodeRat b.y.hi)))

def encodeRows : List (Box ℚ × ℚ) → T
  | [] => .z
  | (b,x)::rest => .p (.p (encodeBox b) (encodeRat x)) (encodeRows rest)

def ratBits (x : ℚ) := 1 + (Nat.log 2 x.num.natAbs + 1) + (Nat.log 2 x.den + 1)

def rowBits (p : Box ℚ × ℚ) :=
  ratBits p.1.x.lo + ratBits p.1.x.hi + ratBits p.1.y.lo + ratBits p.1.y.hi + ratBits p.2

variable {n : ℕ}

def input (ε : ℚ) (a : Bool) (B : Fin n → Box ℚ) (v : Fin n → ℚ) : T :=
  .p (unary n) (.p (flag a) (.p (encodeRat ε) (encodeRows (List.ofFn fun i => (B i,v i)))))

def inputLength (ε : ℚ) (B : Fin n → Box ℚ) (v : Fin n → ℚ) : ℕ :=
  1 + n + ratBits ε + ((List.ofFn fun i => (B i,v i)).map rowBits).sum

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.BitTree Lax610153.BitStacks Lax610153.Computing

open Lax610153.Definitions Lax610153.Dissection Lax610153.WeightedAlgorithm

open Lax610153.Ranking Lax263307.WeightedIndependentSet

def accuracy (ε : ℚ) := max 1 ⌈1 / ε⌉₊

def allowance (d n W N : ℕ) :=
  (if n < W then 2 ^ n else n ^ (d * W)) * (N+2)^d

def BinaryTimeTheorem : Prop :=
  ∃ (p : Code) (d : ℕ), 0 < d ∧
    ∀ {n : ℕ} (ε : ℚ) (a : Bool) (B : Fin n → Box ℚ) (v : Fin n → ℚ),
    0 < ε → (∀ i, proper (B i)) → (∀ i, 0 ≤ v i) →
    let S := independentSet ε a B v
    let W := width (accuracy ε)
    let N := inputLength ε B v
    ∃ (out : T) (t : ℕ), Rep S out ∧
      Runs p (initial (bits (input ε a B v))) (initial (bits out)) t ∧
      t ≤ allowance d n W N ∧
      (2 ≤ n → t ≤ n ^ (d * W) * (N+2)^d) ∧
      Independent a B S ∧
      ∀ U : Family n, Independent a B U → (1-ε)*weight v U ≤ weight v S

end Lax610153.BinaryTime

namespace Lax610153.BinaryTime

open Lax610153.Ranking Lax610153.Definitions Lax610153.Dissection

end Lax610153.BinaryTime
end
