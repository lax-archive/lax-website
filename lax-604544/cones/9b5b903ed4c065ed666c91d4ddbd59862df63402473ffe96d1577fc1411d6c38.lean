-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finite.Sigma
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Lattice
import Mathlib.Data.Prod.Lex
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Finite.Lemmas
import Mathlib.Logic.Basic
import Mathlib.Logic.Equiv.Fin.Basic
import Mathlib.Logic.Equiv.Prod
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Order
import Mathlib.ModelTheory.Semantics
import Mathlib.ModelTheory.Syntax
import Mathlib.Order.PiLex
import Mathlib.SetTheory.Cardinal.Finite
import Mathlib.Tactic.FinCases

-- Lax904597.Problems
section
namespace Lax904597.Problems
end Lax904597.Problems
end

-- Lax904597.SecondOrder
section
namespace Lax904597.SecondOrder

open FirstOrder FirstOrder.Language Lax904597.Problems

/-- A second-order quantifier block: finitely many relation variables, with
given arities. The index type is arbitrary rather than an initial segment of
`ℕ`, so that constructions on blocks can build their natural index types. -/
structure SOBlock : Type 1 where
  /-- The index type of the relation variables of the block. -/
  ι : Type
  /-- A block has finitely many relation variables. -/
  [ιFinite : Finite ι]
  /-- The arity of each relation variable. -/
  arity : ι → ℕ

attribute [instance] SOBlock.ιFinite

variable {L : Language.{0, 0}}

end Lax904597.SecondOrder
end

-- Lax904597.Interpretations
section
namespace Lax904597.Interpretations
end Lax904597.Interpretations
end

-- Lax904597.Relativized
section
namespace Lax904597.Relativized
end Lax904597.Relativized
end

-- Lax904597.Classes
section
namespace Lax904597.Classes
end Lax904597.Classes
end

-- Lax485149.ClassNL
section
namespace Lax485149.ClassNL
end Lax485149.ClassNL
end

-- Lax485149.Problems
section
namespace Lax485149.Problems
end Lax485149.Problems
end

-- Lax904597.Sat
section
namespace Lax904597.Sat
end Lax904597.Sat
end

-- Lax485149.TwoSat
section
namespace Lax485149.TwoSat
end Lax485149.TwoSat
end

-- Lax535992.ClassPTIME
section
namespace Lax535992.ClassPTIME
end Lax535992.ClassPTIME
end

-- Lax535992.HornSat
section
namespace Lax535992.HornSat
end Lax535992.HornSat
end

-- Lax564036.Hierarchy
section
namespace Lax564036.Hierarchy
end Lax564036.Hierarchy
end

-- Lax564036.Tautology
section
namespace Lax564036.Tautology
end Lax564036.Tautology
end

-- Lax604544.RelationIsomorphism
section
namespace Lax604544.RelationIsomorphism

section Generic

variable {A : Type}

/-- Some map is a bijection of the `PV`-vertices onto the `HV`-vertices
carrying `PE`-edges to `HE`-edges *and back*: an isomorphism of the two marked
graphs. -/
def RelIsoOn (PV HV : A → Prop) (PE HE : A → A → Prop) : Prop :=
  ∃ f : A → A, (∀ x, PV x → HV (f x)) ∧
    (∀ x y, PV x → PV y → f x = f y → x = y) ∧
    (∀ y, HV y → ∃ x, PV x ∧ f x = y) ∧
    ∀ x y, PV x → PV y → (PE x y ↔ HE (f x) (f y))

end Generic

end Lax604544.RelationIsomorphism
end

-- Lax604544.DagIsomorphism
section
namespace Lax604544.DagIsomorphism

open Lax904597.Problems Lax485149.Problems Lax604544.RelationIsomorphism

open FirstOrder

open FirstOrder.Language

/-- The relation symbols of the language. -/
inductive twoDagsRel : ℕ → Type where
/-- `patV a`: `a` is a vertex of the pattern DAG. -/
  | patV : twoDagsRel 1
/-- `hostV a`: `a` is a vertex of the host DAG. -/
  | hostV : twoDagsRel 1
/-- `patArc a b`: there is an arc of the pattern DAG from `a` to `b`. -/
  | patArc : twoDagsRel 2
/-- `hostArc a b`: there is an arc of the host DAG from `a` to `b`. -/
  | hostArc : twoDagsRel 2
/-- `patLt a b`: `a` precedes `b` in the pattern's topological order. -/
  | patLt : twoDagsRel 2
/-- `hostLt a b`: `a` precedes `b` in the host's topological order. -/
  | hostLt : twoDagsRel 2
  deriving DecidableEq

/-- The relational language of two directed acyclic graphs: two arc relations
sharing a universe, each with its own vertex mark and its own topological
order. -/
def twoDags : FirstOrder.Language :=
  ⟨fun _ => Empty, twoDagsRel⟩

/-- `patV a`: `a` is a vertex of the pattern DAG. -/
abbrev tdPatV : twoDags.Relations 1 :=
  .patV

/-- `hostV a`: `a` is a vertex of the host DAG. -/
abbrev tdHostV : twoDags.Relations 1 :=
  .hostV

/-- `patArc a b`: there is an arc of the pattern DAG from `a` to `b`. -/
abbrev tdPatArc : twoDags.Relations 2 :=
  .patArc

/-- `hostArc a b`: there is an arc of the host DAG from `a` to `b`. -/
abbrev tdHostArc : twoDags.Relations 2 :=
  .hostArc

/-- `patLt a b`: `a` precedes `b` in the pattern's topological order. -/
abbrev tdPatLt : twoDags.Relations 2 :=
  .patLt

/-- `hostLt a b`: `a` precedes `b` in the host's topological order. -/
abbrev tdHostLt : twoDags.Relations 2 :=
  .hostLt

open FirstOrder

open Language Structure

section Topo

variable {A : Type}

/-- `Lt` is a topological order for the arcs `Arc` on the marked set `V`: a
strict partial order (on `V`) containing the arcs. Its existence is exactly the
acyclicity of the arcs, and it is first-order checkable, which acyclicity
itself is not. -/
def TopoOn (V : A → Prop) (Lt Arc : A → A → Prop) : Prop :=
  (∀ x, V x → ¬Lt x x) ∧
    (∀ x y z, V x → V y → V z → Lt x y → Lt y z → Lt x z) ∧
    ∀ x y, V x → V y → Arc x y → Lt x y

end Topo

section Shorthands

variable {A : Type} [twoDags.Structure A]

/-- `patV a`: `a` is a vertex of the pattern DAG.  -/
def TDPatV {A : Type} [twoDags.Structure A] (a0 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap tdPatV ![a0]

/-- `hostV a`: `a` is a vertex of the host DAG.  -/
def TDHostV {A : Type} [twoDags.Structure A] (a0 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap tdHostV ![a0]

/-- `patArc a b`: there is an arc of the pattern DAG from `a` to `b`.  -/
def TDPatArc {A : Type} [twoDags.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap tdPatArc ![a0, a1]

/-- `hostArc a b`: there is an arc of the host DAG from `a` to `b`.  -/
def TDHostArc {A : Type} [twoDags.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap tdHostArc ![a0, a1]

/-- `patLt a b`: `a` precedes `b` in the pattern's topological order.  -/
def TDPatLt {A : Type} [twoDags.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap tdPatLt ![a0, a1]

/-- `hostLt a b`: `a` precedes `b` in the host's topological order.  -/
def TDHostLt {A : Type} [twoDags.Structure A] (a0 : A) (a1 : A) : Prop :=
  FirstOrder.Language.Structure.RelMap tdHostLt ![a0, a1]

end Shorthands

section Problem

variable (A : Type) [twoDags.Structure A]

/-- Both sides are well-formed – each order relation is a topological order of
its arcs, so both marked arc relations are acyclic – and the two DAGs are
isomorphic. The isomorphism relates the arcs only: the two orders are the
instance's acyclicity witnesses, not part of the structure being matched. -/
def HasDagIso : Prop :=
  Finite A ∧ TopoOn (TDPatV (A := A)) TDPatLt TDPatArc ∧
    TopoOn (TDHostV (A := A)) TDHostLt TDHostArc ∧
    RelIsoOn (TDPatV (A := A)) TDHostV TDPatArc TDHostArc

end Problem

end Lax604544.DagIsomorphism
end

-- Lax604544.Degrees
section
namespace Lax604544.Degrees
end Lax604544.Degrees
end

-- Lax799700.SubgraphIso
section
namespace Lax799700.SubgraphIso
end Lax799700.SubgraphIso
end

-- Lax604544.GraphIsomorphism
section
namespace Lax604544.GraphIsomorphism
end Lax604544.GraphIsomorphism
end

-- Lax624099.ClassRE
section
namespace Lax624099.ClassRE
end Lax624099.ClassRE
end

-- Lax624099.FiniteSatisfiability
section
namespace Lax624099.FiniteSatisfiability
end Lax624099.FiniteSatisfiability
end

-- Lax604544.IsomorphismInvariance
section
namespace Lax604544.IsomorphismInvariance

open FirstOrder FirstOrder.Language

open Lax904597.Problems Lax904597.Interpretations Lax904597.Relativized Lax904597.Classes

open Lax904597.Sat Lax799700.SubgraphIso

open Lax485149.Problems Lax485149.TwoSat Lax485149.ClassNL Lax535992.HornSat Lax535992.ClassPTIME

open Lax564036.Hierarchy Lax564036.Tautology Lax624099.ClassRE Lax624099.FiniteSatisfiability

open Lax604544.Degrees Lax604544.RelationIsomorphism

open Lax604544.GraphIsomorphism Lax604544.DagIsomorphism

/-- Having isomorphic marked acyclic graphs is isomorphism-invariant. -/
axiom hasDagIso_iso : ∀ {A B : Type} [twoDags.Structure A] [twoDags.Structure B],
  (A ≃[twoDags] B) → (HasDagIso A ↔ HasDagIso B)

end Lax604544.IsomorphismInvariance
end
