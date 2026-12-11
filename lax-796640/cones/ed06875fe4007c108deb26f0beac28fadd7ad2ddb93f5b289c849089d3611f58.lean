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

end Lax796640.ProofNetworks
end

-- Lax796640.Certificates
section
namespace Lax796640.Certificates

open Declarations ProofNetworks

/-- Check that every enabled proof rule has its conclusion in the result. -/
def checkClosed (n : Network) (known : List Nat) : Bool :=
  n.rules.all (fun r => !(includes known r.assumptions) || known.contains r.conclusion)

end Lax796640.Certificates
end
