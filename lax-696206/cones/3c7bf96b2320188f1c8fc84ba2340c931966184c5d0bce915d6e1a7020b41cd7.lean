-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA
import Mathlib.Computability.Language

-- Lax696206.Trees
section
namespace Lax696206.Trees
end Lax696206.Trees
end

-- Lax696206.DTDs
section
namespace Lax696206.DTDs
end Lax696206.DTDs
end

-- Lax696206.Documents
section
namespace Lax696206.Documents
end Lax696206.Documents
end

-- Lax696206.ChainDocuments
section
namespace Lax696206.ChainDocuments

open Lax696206.Trees Lax696206.DTDs Lax696206.Documents

/-- The alphabet `Σ = {r, a}`. -/
inductive Label : Type where
  /-- The root label `r`. -/
  | r : Label
  /-- The label `a`. -/
  | a : Label

end Lax696206.ChainDocuments
end

-- Lax696206.Tags
section
namespace Lax696206.Tags

/-- A tag over the alphabet `α`: an opening tag `a` or a closing tag `ā`. -/
inductive Tag (α : Type) : Type where
  /-- The opening tag `a`. -/
  | opening (a : α) : Tag α
  /-- The closing tag `ā`. -/
  | closing (a : α) : Tag α

end Lax696206.Tags
end

-- Lax696206.XmlEncoding
section
namespace Lax696206.XmlEncoding
end Lax696206.XmlEncoding
end

-- Lax696206.ChainEncodings
section
namespace Lax696206.ChainEncodings

open Lax696206.Tags Lax696206.DTDs Lax696206.Documents Lax696206.XmlEncoding
  Lax696206.ChainDocuments

/-- The language `{r aⁿ āⁿ r̄ : n ∈ ℕ}`. -/
def balanced : Language (Tag Label) :=
  {v | ∃ n : ℕ, v = [Tag.opening Label.r] ++ List.replicate n (Tag.opening Label.a) ++
    List.replicate n (Tag.closing Label.a) ++ [Tag.closing Label.r]}

/-- The language `{r aⁿ āⁿ r̄ : n ∈ ℕ}` is not regular. -/
axiom not_isRegular_balanced : ¬ balanced.IsRegular

end Lax696206.ChainEncodings
end
