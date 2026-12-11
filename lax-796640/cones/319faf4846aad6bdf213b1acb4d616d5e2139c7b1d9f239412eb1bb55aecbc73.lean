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

-- Lax796640.Validation
section
namespace Lax796640.Validation
end Lax796640.Validation
end

-- Lax796640.Pipeline
section
namespace Lax796640.Pipeline
end Lax796640.Pipeline
end

-- Lax796640.Certificates
section
namespace Lax796640.Certificates
end Lax796640.Certificates
end

-- Lax796640.RelativeSoundness
section
namespace Lax796640.RelativeSoundness
end Lax796640.RelativeSoundness
end

-- Lax796640.Production
section
namespace Lax796640.Production

open Declarations ProofNetworks Certificates Validation RelativeSoundness Pipeline

/-- A classification retains the assumptions on which it depends. -/
structure Classification where
  assumed : List Nat
  established : List Nat
  deriving DecidableEq, BEq, Repr

end Lax796640.Production
end
