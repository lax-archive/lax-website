-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic

-- Lax796640.Declarations
section
namespace Lax796640.Declarations

/-- Every requested identifier belongs to the supplied list. -/
def includes (available requested : List Nat) : Bool :=
  requested.all available.contains

end Lax796640.Declarations
end

-- Lax796640.ProofNetworks
section
namespace Lax796640.ProofNetworks

open Declarations

/-- One conditional proof, identified by its theorem declaration. -/
structure Rule where
  proofId : Nat
  assumptions : List Nat
  conclusion : Nat
  deriving DecidableEq, BEq, Repr

/-- Statements and the available rules for establishing them. -/
structure Network where
  statements : List Nat
  rules : List Rule
  deriving DecidableEq, BEq, Repr

/-- Rules refer to existing statements and have distinct proof identifiers. -/
def WellFormed (n : Network) : Prop :=
  n.statements.Nodup ∧ (n.rules.map Rule.proofId).Nodup ∧
  ∀ r ∈ n.rules, r.conclusion ∈ n.statements ∧
    ∀ a ∈ r.assumptions, a ∈ n.statements

/-- Establish a statement from designated assumptions using finitely many rules. -/
inductive Derivable (n : Network) (initial : List Nat) : Nat → Prop where
  | assumption {statement : Nat} :
      statement ∈ initial → Derivable n initial statement
  | apply {r : Rule} : r ∈ n.rules →
      (∀ a ∈ r.assumptions, Derivable n initial a) →
      Derivable n initial r.conclusion

end Lax796640.ProofNetworks
end

-- Lax796640.Certificates
section
namespace Lax796640.Certificates

open Declarations ProofNetworks

/-- A step names the statement being established and the proof rule used. -/
structure Step where
  statement : Nat
  proofId : Nat
  deriving DecidableEq, BEq, Repr

/-- Check witnesses in order; each new statement must have a grounded proof. -/
def checkSteps (n : Network) : List Nat → List Step → Option (List Nat)
  | known, [] => some known.eraseDups
  | known, step :: rest =>
      if !known.contains step.statement && n.rules.any (fun r =>
          r.proofId == step.proofId && r.conclusion == step.statement &&
          includes known r.assumptions) then
        checkSteps n (known ++ [step.statement]) rest
      else none

/-- Check that every enabled proof rule has its conclusion in the result. -/
def checkClosed (n : Network) (known : List Nat) : Bool :=
  n.rules.all (fun r => !(includes known r.assumptions) || known.contains r.conclusion)

/-- Proposed production entry point for checking an entire classification. -/
def check (n : Network) (initial : List Nat) (steps : List Step) : Option (List Nat) :=
  match checkSteps n initial steps with
  | none => none
  | some known => if checkClosed n known then some known else none

/-- A statement excluded by an accepted certificate has no finite derivation
in this network from these initial assumptions. -/
axiom unproved_certificate (n : Network) (h : WellFormed n) (initial : List Nat)
    (admitted : ∀ a ∈ initial, a ∈ n.statements) (steps : List Step)
    (known : List Nat) (accepted : check n initial steps = some known)
    (a : Nat) (excluded : a ∉ known) : ¬ Derivable n initial a

end Lax796640.Certificates
end
