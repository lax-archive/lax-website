-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Prod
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

abbrev SetSystem.Vertex {A : RankedSet} {n : ℕ} (S : SetSystem A n) := Fin S.size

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
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.InitialAlgebra
section
namespace Lax369799.InitialAlgebra

open RankedSystems Algebras

noncomputable def initial {A : RankedSet} {n : ℕ} (S : System A n) : S.val.Vertex :=
  Classical.choose S.property.1

end Lax369799.InitialAlgebra
end

-- Lax369799.PathAlgebra
section
namespace Lax369799.PathAlgebra

open RankedSystems Algebras InitialAlgebra

abbrev Result (Q : Type) (n : ℕ) := Q ⊕ (Fin n × Q)

abbrev Carrier (Q : Type) : RankedSet := fun n => Q → Set (Result Q n)

def Halt {Q : Type} (a : Symbol (Carrier Q)) (q r : Q) : Prop :=
  Sum.inl r ∈ a.2 q

def Exit {Q : Type} (a : Symbol (Carrier Q)) (d : ℕ) (q r : Q) : Prop :=
  ∃ i : Fin a.1, i.val = d ∧ Sum.inr (i, r) ∈ a.2 q

inductive Run {Q V : Type} {n : ℕ} (G : Presentation (Carrier Q) n V) :
    V → Q → Result Q n → Prop
  | halt {v q r} (h : Halt (G.label v) q r) : Run G v q (.inl r)
  | exit {v q r i} (d : ℕ)
      (h : Exit (G.label v) d q r) (he : G.edge v d (.inr i)) :
      Run G v q (.inr (i, r))
  | step {v w q r out} (d : ℕ)
      (h : Exit (G.label v) d q r) (he : G.edge v d (.inl w))
      (tail : Run G w r out) : Run G v q out

noncomputable def evaluate {Q : Type} (n : ℕ) (S : System (Carrier Q) n) : Carrier Q n :=
  fun q out => Run S.val.graph (initial S) q out

end Lax369799.PathAlgebra
end
