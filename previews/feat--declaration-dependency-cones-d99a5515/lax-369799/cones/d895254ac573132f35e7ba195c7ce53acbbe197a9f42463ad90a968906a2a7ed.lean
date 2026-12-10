-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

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

def SetSystem.Deterministic {A : RankedSet} {n : ℕ} (S : SetSystem A n) : Prop :=
  (∃ i, S.graph.initial = {i}) ∧ S.graph.root = ∅ ∧
  ∀ v d, d < (S.graph.label v).1 → ∃! t, S.graph.edge v d t

abbrev System (A : RankedSet) (n : ℕ) := {S : SetSystem A n // S.Deterministic}

end Lax369799.RankedSystems
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.Algebras
section
namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism

namespace Lax369799.Algebras

open RankedSystems Morphisms Flattening

abbrev Language (A : RankedSet) := Set (System A 0)

end Lax369799.Algebras
end

-- Lax369799.PolynomialContexts
section
namespace Lax369799.PolynomialContexts.Polynomial
end Lax369799.PolynomialContexts.Polynomial

namespace Lax369799.PolynomialContexts

open RankedSystems Algebras

def withLabels {A B : RankedSet} {n : ℕ} (P : System A n)
    (f : ∀ v, B (P.val.graph.label v).1) : System B n :=
  ⟨{ P.val with graph := { P.val.graph with label := fun v => ⟨(P.val.graph.label v).1, f v⟩ } }, P.property⟩

end Lax369799.PolynomialContexts
end

-- Lax369799.NonemptyPowersets
section
namespace Lax369799.NonemptyPowersets
end Lax369799.NonemptyPowersets
end

-- Lax369799.RecognitionProjection
section
namespace Lax369799.RecognitionProjection

open RankedSystems Algebras PolynomialContexts

def Projected {A B : RankedSet} (η : RankedMap A B) (L : Language A) : Language B :=
  {S | ∃ q : ∀ v, A (S.val.graph.label v).1,
    (∀ v, η _ (q v) = (S.val.graph.label v).2) ∧ withLabels S q ∈ L}

end Lax369799.RecognitionProjection
end
