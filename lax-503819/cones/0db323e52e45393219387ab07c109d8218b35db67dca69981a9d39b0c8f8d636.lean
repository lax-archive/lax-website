-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.Primrec.List
import Mathlib.Computability.Reduce

-- Lax503819.Mortality
section
namespace Lax503819.Mortality

structure Configuration where
  state : ℕ
  tape : List ℕ
  head : ℕ

end Lax503819.Mortality
end
