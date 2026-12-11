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

end Lax796640.Certificates
end
