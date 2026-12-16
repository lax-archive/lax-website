-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA

-- Lax696206.DTDs
section
namespace Lax696206.DTDs

/-- A DTD over the alphabet `α`. -/
structure DTD (α : Type) where
  /-- The root label `r`. -/
  root : α
  /-- The content model `𝗋_a` of each label `a`. -/
  content : α → Language α
  /-- Every content model is regular. -/
  regular : ∀ a, (content a).IsRegular

end Lax696206.DTDs
end
