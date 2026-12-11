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

end Lax796640.ProofNetworks
end

-- Lax796640.Certificates
section
namespace Lax796640.Certificates
end Lax796640.Certificates
end

-- Lax796640.Dependencies
section
namespace Lax796640.Dependencies
end Lax796640.Dependencies
end

-- Lax796640.Validation
section
namespace Lax796640.Validation
end Lax796640.Validation
end

-- Lax796640.RelativeSoundness
section
namespace Lax796640.RelativeSoundness

open Declarations Dependencies ProofNetworks Validation Certificates

/-- Each recorded rule preserves truth when all of its assumptions hold. -/
def RulesSound (n : Network) (meaning : Nat → Prop) : Prop :=
  ∀ r ∈ n.rules, (∀ a ∈ r.assumptions, meaning a) → meaning r.conclusion

end Lax796640.RelativeSoundness
end
