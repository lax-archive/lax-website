-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.Sigma
import Mathlib.Data.Fintype.Sum
import Mathlib.Data.Set.Finite.Basic
import Mathlib.Logic.Relation
import Mathlib.SetTheory.Cardinal.NatCard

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

-- Lax369799.Algebras
section
namespace Lax369799.Algebras
end Lax369799.Algebras

namespace Lax369799.Algebras.Algebra
end Lax369799.Algebras.Algebra

namespace Lax369799.Algebras.AlgebraMorphism
end Lax369799.Algebras.AlgebraMorphism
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

-- Lax369799.TransitionEncoding
section
namespace Lax369799.TransitionEncoding
end Lax369799.TransitionEncoding
end

-- Lax369799.MSORecognition
section
namespace Lax369799.MSORecognition
end Lax369799.MSORecognition
end

-- Lax369799.SetLogic
section
namespace Lax369799.SetLogic.Formula.eval
end Lax369799.SetLogic.Formula.eval

namespace Lax369799.SetLogic

open TransitionSystems

inductive Formula (P : Type) : Type → Type 1
  | subset {X} : X → X → Formula P X
  | initial {X} : X → Formula P X
  | proposition {X} : P → X → Formula P X
  | edge {X} : X → X → Formula P X
  | neg {X} : Formula P X → Formula P X
  | disj {X} : Formula P X → Formula P X → Formula P X
  | existsSet {X} : Formula P (Option X) → Formula P X

end Lax369799.SetLogic
end

-- Lax369799.SetLogicTranslation
section
namespace Lax369799.SetLogicTranslation
end Lax369799.SetLogicTranslation

namespace Lax369799.SetLogicTranslation.translate
end Lax369799.SetLogicTranslation.translate
end

-- Lax369799.QuantitativeRecognition
section
namespace Lax369799.QuantitativeRecognition

open RankedSystems Algebras SetLogic

def logicBound {P : Type} : {X : Type} → Formula P X → ℕ → ℕ
  | _, .subset _ _, k => 2 ^ (4*(k+1))
  | _, .initial _, k => 2 ^ (4*(k+1))
  | _, .proposition _ _, k => 2 ^ (4*(k+1))
  | _, .edge _ _, k => 2 ^ (4*(k+1))
  | _, .neg φ, k => logicBound φ k
  | _, .disj φ ψ, k => logicBound φ k * logicBound ψ k
  | _, .existsSet φ, k => 2 ^ logicBound φ k

end Lax369799.QuantitativeRecognition
end
