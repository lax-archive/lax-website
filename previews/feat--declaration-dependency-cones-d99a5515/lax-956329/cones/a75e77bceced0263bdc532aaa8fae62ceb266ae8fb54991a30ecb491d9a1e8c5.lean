-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Group.Fin.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Fin.Basic

-- Lax434930.PolynomialTime
section
namespace Lax434930
end Lax434930

namespace Lax434930.PolynomialTime
end Lax434930.PolynomialTime
end

-- Lax429075.CNF
section
namespace Lax429075
end Lax429075

namespace Lax429075.CNF
end Lax429075.CNF

namespace Lax429075.CNF.Literal
end Lax429075.CNF.Literal
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding
end Lax429075.Encoding

namespace Lax429075.Encoding.decodeCNF
end Lax429075.Encoding.decodeCNF

namespace Lax429075.Encoding.encodeList
end Lax429075.Encoding.encodeList

namespace Lax429075.Encoding.parseList
end Lax429075.Encoding.parseList

namespace Lax429075.Encoding.parseLiteral
end Lax429075.Encoding.parseLiteral

namespace Lax429075.Encoding.parseNat
end Lax429075.Encoding.parseNat
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates
end Lax434930.Certificates

namespace Lax434930.Certificates.pair
end Lax434930.Certificates.pair

namespace Lax434930.Certificates.unpair
end Lax434930.Certificates.unpair
end

-- Lax429075.Satisfiability
section
namespace Lax429075.Satisfiability
end Lax429075.Satisfiability
end

-- Lax228581.TwinWidth
section
namespace Lax228581
end Lax228581

namespace Lax228581.TwinWidth
end Lax228581.TwinWidth

namespace Lax228581.TwinWidth.PartitionSequence
end Lax228581.TwinWidth.PartitionSequence
end

-- Lax434930.NondeterministicPolynomialTime
section
namespace Lax434930.NondeterministicPolynomialTime
end Lax434930.NondeterministicPolynomialTime
end

-- Lax956329.Instances
section
namespace Lax956329
end Lax956329

namespace Lax956329.Instances
end Lax956329.Instances

namespace Lax956329.Instances.Graph
end Lax956329.Instances.Graph

namespace Lax956329.Instances.Instance
end Lax956329.Instances.Instance
end

-- Lax956329.Hierarchy
section
namespace Lax956329.Hierarchy

open Instances Lax434930.PolynomialTime

abbrev Owner (m : ℕ) := Fin m × Fin m

abbrev Label := Fin 8

abbrev Port := Fin 20

def Congruent {m : ℕ} (d : ℕ) (x y : Owner m) : Prop :=
  x.1.val % d = y.1.val % d ∧ x.2.val % d = y.2.val % d

structure System (b : ℕ) where
  m : ℕ
  positive : 0 < m
  radices : List ℕ
  product_eq : radices.prod = m
  branching : ∀ r ∈ radices, 1 ≤ r ∧ r * r ≤ b
  move : Port → Equiv.Perm (Owner m)
  preserves : ∀ i j x y, Congruent (radices.take j).prod (move i x) (move i y) ↔
    Congruent (radices.take j).prod x y
  accept : Port → Owner m → Label → Label → Bool
  reverse : Equiv.Perm Port
  involution : ∀ i, reverse (reverse i) = i
  inverse_move : ∀ i, move (reverse i) = (move i).symm
  reverse_test : ∀ i x c d, accept (reverse i) (move i x) d c = accept i x c d

variable {b : ℕ}

end Lax956329.Hierarchy
end

-- Lax956329.Amplification
section
namespace Lax956329.Amplification
end Lax956329.Amplification

namespace Lax956329.Amplification.Schedule
end Lax956329.Amplification.Schedule
end

-- Lax956329.OneRound
section
namespace Lax956329.OneRound

open Hierarchy Amplification Instances Lax434930.PolynomialTime

/-- A modular shear with a constant translation in the first coordinate. -/
def shear (m : ℕ) [NeZero m] (k c : ℕ) : Equiv.Perm (Owner m) where
  toFun z := (z.1+Fin.ofNat m (k*z.2.val+c),z.2)
  invFun z := (z.1-Fin.ofNat m (k*z.2.val+c),z.2)
  left_inv z := Prod.ext (add_sub_cancel_right ..) rfl
  right_inv z := Prod.ext (sub_add_cancel ..) rfl

def vertical (m : ℕ) [NeZero m] (k c : ℕ) : Equiv.Perm (Owner m) :=
  ((Equiv.prodComm _ _).trans (shear m k c)).trans (Equiv.prodComm _ _)

def forward (i : Fin 10) : Port := finSumFinEquiv (Sum.inl i : Fin 10 ⊕ Fin 10)

def backward (i : Fin 10) : Port := finSumFinEquiv (Sum.inr i : Fin 10 ⊕ Fin 10)

def Affine {b : ℕ} (S : System b) : Prop :=
  letI : NeZero S.m := ⟨S.positive.ne'⟩
  (∀ i, S.reverse (forward i) = backward i) ∧
  S.move (forward 2) = shear S.m 2 0 ∧ S.move (forward 3) = shear S.m 2 1 ∧
  S.move (forward 4) = vertical S.m 2 0 ∧ S.move (forward 5) = vertical S.m 2 1 ∧
  S.move (forward 9) = Equiv.refl _

end Lax956329.OneRound
end

-- Lax956329.OccurrenceLayout
section
namespace Lax956329.OccurrenceLayout

open Hierarchy OneRound

structure Pattern (s : ℕ) where
  localMove : Fin 4 → Equiv.Perm (Owner s)
  mate : Equiv.Perm (Owner s)
  paired : Function.Involutive mate
  route : Owner s → List Port

def walk {b : ℕ} (S : System b) : List Port → Equiv.Perm (Owner S.m)
  | [] => Equiv.refl _
  | i :: is => (S.move i).trans (walk S is)

/-- A low coordinate gives the occurrence type, and the high coordinate gives its owner. -/
def number (s m : ℕ) : Owner s × Owner m ≃ Owner (s*m) :=
  let c : Fin m × Fin s ≃ Fin (s*m) := finProdFinEquiv.trans (finCongr (Nat.mul_comm m s))
  { toFun := fun (a,u) => (c (u.1,a.1),c (u.2,a.2))
    invFun := fun z => (((c.symm z.1).2,(c.symm z.2).2),((c.symm z.1).1,(c.symm z.2).1))
    left_inv := by rintro ⟨⟨a,b⟩,⟨u,v⟩⟩; simp
    right_inv := by rintro ⟨u,v⟩; simp }

/-- The four local, four global, matching and identity generators are followed by their inverses. -/
def locals : Fin 4 → Fin 10 := ![0,1,6,7]

axiom layout {b s : ℕ} (S : System b) (P : Pattern s) (hs : 0 < s) (branch : s*s ≤ b)
    (test : Owner s → Owner S.m → Label → Label → Bool) :
    ∃ T : System b, ∃ eq : T.m = s*S.m,
      T.radices = s :: S.radices ∧ Affine T ∧
      let e := (number s S.m).trans ((finCongr eq.symm).prodCongr (finCongr eq.symm))
      (∀ i a u, T.move (forward (locals i)) (e (a,u)) = e (P.localMove i a,u)) ∧
      (∀ a u, T.move (forward 8) (e (a,u)) =
        e (P.mate a,walk S (P.route (P.mate a)) ((walk S (P.route a)).symm u))) ∧
      (∀ i a u c d, T.accept (forward (locals i)) (e (a,u)) c d = decide (c=d)) ∧
      (∀ a u c d, T.accept (forward 8) (e (a,u)) c d = test a u c d) ∧
      (∀ i : Fin 10, (∀ j, locals j ≠ i) → i ≠ 8 → ∀ v c d, T.accept (forward i) v c d = true)

end Lax956329.OccurrenceLayout
end
