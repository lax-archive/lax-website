-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Finset.Image
import Mathlib.Logic.Equiv.Basic

-- Lax956329.SheetPrefixes
section
namespace Lax956329.SheetPrefixes

/-- Part zero is the prefix. Singleton sheet $i$ has positive part label $i+1$. -/
def part (q i : ℕ) : ℕ := if i < q then 0 else i+1

def neighbors (π : Equiv.Perm ℕ) (p q : ℕ) : Finset ℕ :=
  (Finset.range p).image fun i => part q (π i)

axiom transposition (p q i j : ℕ) (h : p ≤ q+1) :
    (neighbors (Equiv.swap i j) p q).card ≤ 3

end Lax956329.SheetPrefixes
end
