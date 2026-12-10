-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Option
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799
end Lax369799

namespace Lax369799.RankedSystems
end Lax369799.RankedSystems

namespace Lax369799.RankedSystems.Presentation
end Lax369799.RankedSystems.Presentation

namespace Lax369799.RankedSystems.SetSystem
end Lax369799.RankedSystems.SetSystem

namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum
end

-- Lax369799.Flattening
section
namespace Lax369799.Flattening
end Lax369799.Flattening

namespace Lax369799.Flattening.SetContext
end Lax369799.Flattening.SetContext

namespace Lax369799.Flattening.substitution
end Lax369799.Flattening.substitution
end

-- Lax369799.Morphisms
section
namespace Lax369799.Morphisms
end Lax369799.Morphisms

namespace Lax369799.Morphisms.Morphism
end Lax369799.Morphisms.Morphism
end

-- Lax369799.PresentationCovers
section
namespace Lax369799.PresentationCovers
end Lax369799.PresentationCovers

namespace Lax369799.PresentationCovers.Cover
end Lax369799.PresentationCovers.Cover
end

-- Lax369799.ContextDecomposition
section
namespace Lax369799.ContextDecomposition.Boundary
end Lax369799.ContextDecomposition.Boundary

namespace Lax369799.ContextDecomposition.piece
end Lax369799.ContextDecomposition.piece

namespace Lax369799.ContextDecomposition.recomposePresentation
end Lax369799.ContextDecomposition.recomposePresentation

namespace Lax369799.ContextDecomposition

open RankedSystems Morphisms Flattening

abbrev CopyVertex (k : ℕ) (V : Type) := Option (Fin (k + 1) × V)

end Lax369799.ContextDecomposition
end
