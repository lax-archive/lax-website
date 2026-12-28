-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d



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
