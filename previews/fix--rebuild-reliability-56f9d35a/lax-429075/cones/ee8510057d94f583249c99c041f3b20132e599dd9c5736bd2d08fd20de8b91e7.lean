-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable

-- Lax429075.CNF
section
namespace Lax429075.CNF

structure Literal where
  index : ℕ
  positive : Bool
  deriving DecidableEq

end Lax429075.CNF
end

-- Lax429075.Circuits
section
namespace Lax429075.Circuits
end Lax429075.Circuits
end

-- Lax429075.Tseitin
section
namespace Lax429075.Tseitin

open CNF Circuits

def negative (i : ℕ) : Literal := ⟨i, false⟩

end Lax429075.Tseitin
end
