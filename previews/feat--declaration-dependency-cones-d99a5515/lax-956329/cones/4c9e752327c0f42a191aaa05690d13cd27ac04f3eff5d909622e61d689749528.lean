-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Combinatorics.SimpleGraph.Basic
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finite.Prod
import Mathlib.Data.Finite.Sum
import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Nat.Lattice
import Mathlib.Data.Set.Card
import Mathlib.Logic.Equiv.Basic
import Mathlib.SetTheory.Cardinal.Finite

-- Lax956329.PermutationCovers
section
namespace Lax956329.PermutationCovers.IsCover
end Lax956329.PermutationCovers.IsCover

namespace Lax956329.PermutationCovers

structure Matchings {D : Type} (B : SimpleGraph D) (O : Type) where
  move : D → D → Equiv.Perm O
  reverse : ∀ {a b}, B.Adj a b → move b a = (move a b).symm

def graph {D O : Type} {B : SimpleGraph D} (M : Matchings B O) : SimpleGraph (D × O) where
  Adj x y := B.Adj x.1 y.1 ∧ M.move x.1 y.1 x.2 = y.2
  symm := ⟨fun _ _ ⟨edge,eq⟩ => ⟨edge.symm, by rw [M.reverse edge,← eq,Equiv.symm_apply_apply]⟩⟩
  loopless := ⟨fun _ h => h.1.ne rfl⟩

end Lax956329.PermutationCovers
end

-- Lax956329.SheetPrefixes
section
namespace Lax956329.SheetPrefixes

/-- Part zero is the prefix. Singleton sheet $i$ has positive part label $i+1$. -/
def part (q i : ℕ) : ℕ := if i < q then 0 else i+1

end Lax956329.SheetPrefixes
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

-- Lax956329.Subdivision
section
namespace Lax956329.Subdivision
end Lax956329.Subdivision

namespace Lax956329.Subdivision.forward
end Lax956329.Subdivision.forward
end

-- Lax956329.SupportSequence
section
namespace Lax956329.SupportSequence
end Lax956329.SupportSequence
end

-- Lax956329.CoverPass
section
namespace Lax956329.CoverPass.Presentation
end Lax956329.CoverPass.Presentation

namespace Lax956329.CoverPass

open PermutationCovers SheetPrefixes Instances

def label {V : Type} {r : ℕ} (p : V → ℕ) (x : V × Fin r) : V × ℕ := (x.1,part (p x.1) x.2.val)

def visible {V : Type} {G : SimpleGraph V} {r : ℕ} (M : Matchings G (Fin r)) (p : V → ℕ) (a : V × ℕ) :
    Set (V × ℕ) := {b | b ≠ a ∧ ∃ x y, label p x = a ∧ label p y = b ∧ (graph M).Adj x y}

/-- The three possible neighborhoods along the subdivided base. The order is used
only on identity edges whose far prefix must be updated before the near one. -/
def Ordered {V : Type} {G : SimpleGraph V} {r : ℕ} (M : Matchings G (Fin r)) (phase : V → ℕ) : Prop :=
  ∀ a, ((G.neighborSet a).ncard ≤ 4 ∧ ∀ b, G.Adj a b → M.move a b = Equiv.refl _ ∧ phase b < phase a) ∨
    ((G.neighborSet a).ncard ≤ 2 ∧ ∀ b, G.Adj a b → M.move a b = Equiv.refl _) ∨
    (∃ c d, (∀ b, G.Adj a b → b = c ∨ b = d) ∧ phase c < phase a ∧ M.move a c = Equiv.refl _ ∧
      (M.move a d = Equiv.refl _ ∨ ∃ i j, M.move a d = Equiv.swap i j))

axiom width {V : Type} [Fintype V] {G : SimpleGraph V} {r j : ℕ}
    (M : Matchings G (Fin r)) (phase p : V → ℕ) (order : Ordered M phase)
    (one : ∀ v, j ≤ p v ∧ p v ≤ j+1) (early : ∀ u v, phase u < phase v → p v ≤ p u)
    (a : V × ℕ) : (visible M p a).ncard ≤ 4

end Lax956329.CoverPass
end
