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

def System.order (S : System b) := S.m * S.m

def System.satisfied (S : System b) : Prop :=
  ∃ σ : Owner S.m → Label, ∀ i x, S.accept i x (σ x) (σ (S.move i x)) = true

def System.failed (S : System b) (σ : Owner S.m → Label) : ℕ :=
  ∑ i : Port, (Finset.univ.filter fun x => S.accept i x (σ x) (σ (S.move i x)) = false).card

end Lax956329.Hierarchy
end

-- Lax956329.Amplification
section
namespace Lax956329.Amplification.Schedule
end Lax956329.Amplification.Schedule

namespace Lax956329.Amplification

open Instances Hierarchy Lax434930.PolynomialTime

/-- All assignments fail at least a fraction $g$ of the directed ports. -/
def LowerBound {b : ℕ} (S : System b) (g : ℝ) : Prop :=
  ∀ σ, g * (20 * S.order) ≤ S.failed σ

end Lax956329.Amplification
end

-- Lax956329.OneRound
section
namespace Lax956329.OneRound
end Lax956329.OneRound
end

-- Lax956329.OccurrenceLayout
section
namespace Lax956329.OccurrenceLayout.Pattern
end Lax956329.OccurrenceLayout.Pattern

namespace Lax956329.OccurrenceLayout.number
end Lax956329.OccurrenceLayout.number

namespace Lax956329.OccurrenceLayout

open Hierarchy OneRound

def walk {b : ℕ} (S : System b) : List Port → Equiv.Perm (Owner S.m)
  | [] => Equiv.refl _
  | i :: is => (S.move i).trans (walk S is)

end Lax956329.OccurrenceLayout
end

-- Lax956329.WalkPower
section
namespace Lax956329.WalkPower

open Hierarchy Amplification OccurrenceLayout

def Spectral {b : ℕ} (S : System b) (lam : ℝ) : Prop :=
  ∀ f : Owner S.m → ℝ, (∑ x, f x) = 0 →
    (∑ x, ((∑ i : Port, f (S.move i x)) / 20)^2) ≤ lam^2 * ∑ x, (f x)^2

def bad {b a d : ℕ} (S : System b) (word : Fin d → List Port)
    (test : Fin d → Owner S.m → Fin a → Fin a → Bool) (σ : Owner S.m → Fin a) : ℕ :=
  (Finset.univ.filter (fun z : Owner S.m × Fin d =>
    test z.2 z.1 (σ z.1) (σ (walk S (word z.2) z.1)) = false)).card

axiom power (lam : ℝ) (lo : 0 ≤ lam) (hi : lam < 1) (gain : ℕ) (hg : 0 < gain) :
    ∃ cutoff : ℝ, 0 < cutoff ∧ ∃ a d : ℕ, 0 < a ∧ 0 < d ∧ ∃ word : Fin d → List Port,
    ∀ {b : ℕ} (S : System b), Spectral S lam →
      ∃ test : Fin d → Owner S.m → Fin a → Fin a → Bool,
        (S.satisfied → ∃ σ : Owner S.m → Fin a, ∀ i x, test i x (σ x) (σ (walk S (word i) x)) = true) ∧
        ∀ g : ℝ, 0 ≤ g → LowerBound S g → ∀ σ,
          (gain : ℝ) * min g cutoff * (d*S.order) ≤ bad S word test σ

end Lax956329.WalkPower
end
