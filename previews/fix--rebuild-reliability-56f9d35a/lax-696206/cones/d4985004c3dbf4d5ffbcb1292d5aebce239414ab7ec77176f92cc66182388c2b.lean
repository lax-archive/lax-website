-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.DFA

-- Lax696206.Trees
section
namespace Lax696206.Trees
end Lax696206.Trees
end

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

/-- The DTD `τ` has the root label `r` and the rules `r → a | ε` and `a → a | ε`. -/
def HasChainRules (τ : DTD Label) : Prop :=
  τ.root = Label.r ∧ τ.content Label.r = {[Label.a], []} ∧
    τ.content Label.a = {[Label.a], []}

end Lax696206.ChainDocuments
end
