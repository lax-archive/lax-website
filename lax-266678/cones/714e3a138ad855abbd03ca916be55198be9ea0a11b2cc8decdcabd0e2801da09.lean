-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.Card
import Mathlib.Order.Basic

-- Lax977378.Logic
section
namespace Lax977378.Logic
end Lax977378.Logic
end

-- Lax977378.RecordTests
section
namespace Lax977378.RecordTests
end Lax977378.RecordTests
end

-- Lax266678.WindowRank
section
namespace Lax266678.WindowRank

open Lax977378.Logic Lax977378.RecordTests

def bound (b r cap U R : Nat) : Nat := max (b+r+cap+4) (U+max R (b+r)+5)

end Lax266678.WindowRank
end
