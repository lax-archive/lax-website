-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Real.Basic
import Mathlib.Data.Set.Card

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

/-- A language of finite binary strings. -/
abbrev Language := Set Word

end Lax434930.PolynomialTime
end

-- Lax429075.CNF
section
namespace Lax429075.CNF

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

abbrev Clause := List Literal

abbrev Formula := List Clause

abbrev Assignment := ℕ → Bool

def Literal.eval (l : Literal) (ρ : Assignment) : Bool :=
  if l.positive then ρ l.index else !(ρ l.index)

def eval (F : Formula) (ρ : Assignment) : Bool :=
  F.all fun C => C.any fun l => l.eval ρ

def Satisfiable (F : Formula) : Prop := ∃ ρ, eval F ρ = true

end Lax429075.CNF
end

-- Lax429075.Encoding
section
namespace Lax429075.Encoding.decodeCNF
end Lax429075.Encoding.decodeCNF

namespace Lax429075.Encoding.parseList
end Lax429075.Encoding.parseList

namespace Lax429075.Encoding.parseLiteral
end Lax429075.Encoding.parseLiteral

namespace Lax429075.Encoding.parseNat
end Lax429075.Encoding.parseNat

namespace Lax429075.Encoding

open CNF Lax434930.PolynomialTime

def encodeList {α : Type} (encode : α → Word) : List α → Word
  | [] => [false]
  | a :: as => true :: (encode a ++ encodeList encode as)

def encodeNat (n : ℕ) : Word := List.replicate n true ++ [false]

def encodeLiteral (l : Literal) : Word := encodeNat l.index ++ [l.positive]

def encodeClause : Clause → Word := encodeList encodeLiteral

def encodeCNF : Formula → Word := encodeList encodeClause

end Lax429075.Encoding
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

open CNF Encoding Lax434930.PolynomialTime Lax434930.Certificates

def SAT : Language := {w | ∃ F, encodeCNF F = w ∧ Satisfiable F}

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
namespace Lax956329.Instances.Graph
end Lax956329.Instances.Graph

namespace Lax956329.Instances.Instance
end Lax956329.Instances.Instance

namespace Lax956329.Instances

open Lax228581.TwinWidth Lax434930.PolynomialTime Lax434930.NondeterministicPolynomialTime

abbrev Poly (f : Word → Word) := Nonempty (Turing.TM2ComputableInPolyTime id id f)

abbrev numeral := Lax429075.Encoding.encodeNat

end Lax956329.Instances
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

def System.order (S : System b) := S.m * S.m

def System.satisfied (S : System b) : Prop :=
  ∃ σ : Owner S.m → Label, ∀ i x, S.accept i x (σ x) (σ (S.move i x)) = true

def System.failed (S : System b) (σ : Owner S.m → Label) : ℕ :=
  ∑ i : Port, (Finset.univ.filter fun x => S.accept i x (σ x) (σ (S.move i x)) = false).card

/-- The explicit radix list, reverse-port table, endpoint coordinates and truth tables. -/
def System.bits (S : System b) : Word :=
  numeral S.m ++ Lax429075.Encoding.encodeList numeral S.radices ++
    (List.finRange 20).flatMap fun i => numeral (S.reverse i).val ++
      (List.finRange S.m).flatMap fun x => (List.finRange S.m).flatMap fun y =>
        let v := (x, y)
        let w := S.move i v
        numeral w.1.val ++ numeral w.2.val ++
          (List.finRange 8).flatMap fun c => (List.finRange 8).map fun d => S.accept i v c d

end Lax956329.Hierarchy
end

-- Lax956329.Amplification
section
namespace Lax956329.Amplification

open Instances Hierarchy Lax434930.PolynomialTime

/-- All assignments fail at least a fraction $g$ of the directed ports. -/
def LowerBound {b : ℕ} (S : System b) (g : ℝ) : Prop :=
  ∀ σ, g * (20 * S.order) ≤ S.failed σ

/-- Systems before and after each of the prescribed rounds. Indices past
the last round are immaterial. -/
structure Schedule (b : ℕ) where
  rounds : ℕ
  system : ℕ → System b
  enough : 20 * (system 0).order ≤ 2 ^ rounds

/-- The uniform grid, powering, assignment-tester, and degree-reduction
constructions of Section 1. The cutoff and branching bound are fixed before
the input is read. Only the last system is needed as machine output. -/
axiom construction : ∃ b t : ℕ, 0 < t ∧ ∃ f : Word → Word, Poly f ∧
    ∀ x, ∃ R : Schedule b, f x = (R.system R.rounds).bits ∧
      (x ∈ Lax429075.Satisfiability.SAT → (R.system 0).satisfied) ∧
      (x ∉ Lax429075.Satisfiability.SAT → ∀ σ, 1 ≤ (R.system 0).failed σ) ∧
      ∀ i < R.rounds, ((R.system i).satisfied → (R.system (i+1)).satisfied) ∧
        ∀ g : ℝ, 0 ≤ g → LowerBound (R.system i) g →
          LowerBound (R.system (i+1)) (2 * min g (1 / (t : ℝ)))

end Lax956329.Amplification
end
