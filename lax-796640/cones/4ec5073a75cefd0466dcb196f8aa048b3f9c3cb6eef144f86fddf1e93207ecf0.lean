-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.List.Basic

-- Lax796640.Declarations
section
namespace Lax796640.Declarations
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

/-- Establish a statement from designated assumptions using finitely many rules. -/
inductive Derivable (n : Network) (initial : List Nat) : Nat → Prop where
  | assumption {statement : Nat} :
      statement ∈ initial → Derivable n initial statement
  | apply {r : Rule} : r ∈ n.rules →
      (∀ a ∈ r.assumptions, Derivable n initial a) →
      Derivable n initial r.conclusion

end Lax796640.ProofNetworks
end

-- Lax796640.Stability
section
namespace Lax796640.Stability

open ProofNetworks

/-- Rename statement identifiers in assumptions and conclusions. Proof ids stay fixed. -/
def rename (f : Nat → Nat) (n : Network) : Network where
  statements := n.statements.map f
  rules := n.rules.map (fun r =>
    { r with assumptions := r.assumptions.map f, conclusion := f r.conclusion })

/-- An injective renaming preserves and reflects derivability. -/
axiom renaming_exact (n : Network) (f : Nat → Nat) (injective : Function.Injective f)
    (initial : List Nat) (a : Nat) :
    Derivable (rename f n) (initial.map f) (f a) ↔ Derivable n initial a

end Lax796640.Stability
end
