-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Powerset
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation

-- Lax369799.RankedSystems
section
namespace Lax369799.RankedSystems.Presentation
end Lax369799.RankedSystems.Presentation

namespace Lax369799.RankedSystems.SetSystem
end Lax369799.RankedSystems.SetSystem

namespace Lax369799.RankedSystems.sum
end Lax369799.RankedSystems.sum

namespace Lax369799.RankedSystems

abbrev RankedSet := ℕ → Type

end Lax369799.RankedSystems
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

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
end

-- Lax369799.PolynomialContexts
section
namespace Lax369799.PolynomialContexts
end Lax369799.PolynomialContexts

namespace Lax369799.PolynomialContexts.Polynomial
end Lax369799.PolynomialContexts.Polynomial
end

-- Lax369799.NonemptyPowersets
section
namespace Lax369799.NonemptyPowersets
end Lax369799.NonemptyPowersets
end

-- Lax369799.RecognitionProjection
section
namespace Lax369799.RecognitionProjection
end Lax369799.RecognitionProjection
end

-- Lax369799.TransitionSystems
section
namespace Lax369799.TransitionSystems
end Lax369799.TransitionSystems

namespace Lax369799.TransitionSystems.TransitionSystem
end Lax369799.TransitionSystems.TransitionSystem
end

-- Lax369799.MonadicSecondOrder
section
namespace Lax369799.MonadicSecondOrder
end Lax369799.MonadicSecondOrder

namespace Lax369799.MonadicSecondOrder.Formula
end Lax369799.MonadicSecondOrder.Formula

namespace Lax369799.MonadicSecondOrder.Formula.disj
end Lax369799.MonadicSecondOrder.Formula.disj

namespace Lax369799.MonadicSecondOrder.Formula.edge
end Lax369799.MonadicSecondOrder.Formula.edge

namespace Lax369799.MonadicSecondOrder.Formula.equal
end Lax369799.MonadicSecondOrder.Formula.equal

namespace Lax369799.MonadicSecondOrder.Formula.eval
end Lax369799.MonadicSecondOrder.Formula.eval

namespace Lax369799.MonadicSecondOrder.Formula.existsSet
end Lax369799.MonadicSecondOrder.Formula.existsSet

namespace Lax369799.MonadicSecondOrder.Formula.existsVertex
end Lax369799.MonadicSecondOrder.Formula.existsVertex

namespace Lax369799.MonadicSecondOrder.Formula.initial
end Lax369799.MonadicSecondOrder.Formula.initial

namespace Lax369799.MonadicSecondOrder.Formula.member
end Lax369799.MonadicSecondOrder.Formula.member

namespace Lax369799.MonadicSecondOrder.Formula.neg
end Lax369799.MonadicSecondOrder.Formula.neg

namespace Lax369799.MonadicSecondOrder.Formula.proposition
end Lax369799.MonadicSecondOrder.Formula.proposition
end

-- Lax369799.SetLogic
section
namespace Lax369799.SetLogic
end Lax369799.SetLogic

namespace Lax369799.SetLogic.Formula
end Lax369799.SetLogic.Formula

namespace Lax369799.SetLogic.Formula.disj
end Lax369799.SetLogic.Formula.disj

namespace Lax369799.SetLogic.Formula.edge
end Lax369799.SetLogic.Formula.edge

namespace Lax369799.SetLogic.Formula.eval
end Lax369799.SetLogic.Formula.eval

namespace Lax369799.SetLogic.Formula.existsSet
end Lax369799.SetLogic.Formula.existsSet

namespace Lax369799.SetLogic.Formula.initial
end Lax369799.SetLogic.Formula.initial

namespace Lax369799.SetLogic.Formula.neg
end Lax369799.SetLogic.Formula.neg

namespace Lax369799.SetLogic.Formula.proposition
end Lax369799.SetLogic.Formula.proposition

namespace Lax369799.SetLogic.Formula.subset
end Lax369799.SetLogic.Formula.subset
end

-- Lax369799.SetLogicTranslation
section
namespace Lax369799.SetLogicTranslation
end Lax369799.SetLogicTranslation

namespace Lax369799.SetLogicTranslation.translate
end Lax369799.SetLogicTranslation.translate
end

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding
end Lax369799.TransitionEncoding
end

-- Lax369799.SetLogicRecognition
section
namespace Lax369799.SetLogicRecognition.AtomicRecognizable
end Lax369799.SetLogicRecognition.AtomicRecognizable

namespace Lax369799.SetLogicRecognition

open RankedSystems Algebras SetLogic TransitionEncoding

abbrev Alphabet (P X : Type) : RankedSet := fun _ => Set P × Set X

end Lax369799.SetLogicRecognition
end
