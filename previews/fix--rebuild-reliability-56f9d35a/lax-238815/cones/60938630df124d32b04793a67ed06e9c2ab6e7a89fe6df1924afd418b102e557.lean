-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax238815.Syntax
section
namespace Lax238815.Syntax

/-- The two variables. -/
inductive Var
  | x
  | y
  deriving DecidableEq

/-- A term is a variable or a constant symbol. -/
inductive Term (κ : Type)
  | var (v : Var)
  | const (c : κ)

/-- The distinguished binary symbols: `le i` is the symbol `⪯ᵢ` of a linear
order and `succ i` is the symbol `Sᵢ` of its successor relation. -/
inductive OrdSym
  | le (i : ℕ)
  | succ (i : ℕ)

/-- An atom: an equality, a distinguished symbol applied to two terms, or a
predicate name applied to a list of terms, whose length is its arity. -/
inductive Atom (ν κ : Type)
  | eq (s t : Term κ)
  | ord (o : OrdSym) (s t : Term κ)
  | rel (P : ν) (ts : List (Term κ))

/-- The formulas of the two-variable fragment with counting quantifiers. -/
inductive Formula (ν κ : Type)
  | verum
  | atom (a : Atom ν κ)
  | neg (φ : Formula ν κ)
  | and (φ ψ : Formula ν κ)
  | or (φ ψ : Formula ν κ)
  | ex (v : Var) (φ : Formula ν κ)
  | all (v : Var) (φ : Formula ν κ)
  | exGe (n : ℕ) (v : Var) (φ : Formula ν κ)

variable {ν κ : Type}

/-- The variable `x` as a term. -/
def Term.x : Term κ := .var .x

/-- The variable `y` as a term. -/
def Term.y : Term κ := .var .y

/-- The variables of a term. -/
def Term.vars : Term κ → Set Var
  | .var v => {v}
  | .const _ => ∅

/-- The constants of a term. -/
def Term.consts : Term κ → Set κ
  | .var _ => ∅
  | .const c => {c}

/-- The terms of an atom, in order. -/
def Atom.terms : Atom ν κ → List (Term κ)
  | .eq s t => [s, t]
  | .ord _ s t => [s, t]
  | .rel _ ts => ts

/-- The variables that occur in an atom. -/
def Atom.vars (a : Atom ν κ) : Set Var := {v | ∃ t ∈ a.terms, v ∈ t.vars}

/-- The constants that occur in an atom. -/
def Atom.consts (a : Atom ν κ) : Set κ := {c | ∃ t ∈ a.terms, c ∈ t.consts}

/-- The size of an atom. -/
def Atom.size : Atom ν κ → ℕ
  | .eq _ _ => 3
  | .ord _ _ _ => 3
  | .rel _ ts => 1 + ts.length

namespace Formula

/-- The conjunction of a list of formulas; the empty conjunction is `⊤`. -/
def bigAnd : List (Formula ν κ) → Formula ν κ
  | [] => .verum
  | φ :: l => .and φ (bigAnd l)

/-- `s = t`. -/
def eq (s t : Term κ) : Formula ν κ := .atom (.eq s t)

/-- The atoms that occur in a formula. -/
def atoms : Formula ν κ → Set (Atom ν κ)
  | .verum => ∅
  | .atom a => {a}
  | .neg φ => φ.atoms
  | .and φ ψ => φ.atoms ∪ ψ.atoms
  | .or φ ψ => φ.atoms ∪ ψ.atoms
  | .ex _ φ => φ.atoms
  | .all _ φ => φ.atoms
  | .exGe _ _ φ => φ.atoms

/-- The free variables of a formula. -/
def freeVars : Formula ν κ → Set Var
  | .verum => ∅
  | .atom a => a.vars
  | .neg φ => φ.freeVars
  | .and φ ψ => φ.freeVars ∪ ψ.freeVars
  | .or φ ψ => φ.freeVars ∪ ψ.freeVars
  | .ex v φ => φ.freeVars \ {v}
  | .all v φ => φ.freeVars \ {v}
  | .exGe _ v φ => φ.freeVars \ {v}

/-- A sentence is a formula without free variables. -/
def IsSentence (φ : Formula ν κ) : Prop := φ.freeVars = ∅

/-- A formula without counting quantifiers: a formula of `FO²`. -/
def CountingFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.CountingFree
  | .and φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .or φ ψ => φ.CountingFree ∧ ψ.CountingFree
  | .ex _ φ => φ.CountingFree
  | .all _ φ => φ.CountingFree
  | .exGe _ _ _ => False

/-- A formula without quantifiers. -/
def QuantifierFree : Formula ν κ → Prop
  | .verum => True
  | .atom _ => True
  | .neg φ => φ.QuantifierFree
  | .and φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .or φ ψ => φ.QuantifierFree ∧ ψ.QuantifierFree
  | .ex _ _ => False
  | .all _ _ => False
  | .exGe _ _ _ => False

/-- The size `|φ|` of a formula. -/
def size : Formula ν κ → ℕ
  | .verum => 1
  | .atom a => a.size
  | .neg φ => 1 + φ.size
  | .and φ ψ => 1 + φ.size + ψ.size
  | .or φ ψ => 1 + φ.size + ψ.size
  | .ex _ φ => 2 + φ.size
  | .all _ φ => 2 + φ.size
  | .exGe n _ φ => 2 + (Nat.bits n).length + φ.size

/-- The predicate symbols of a formula: the names that occur in it, each with
the arity it is used with. -/
def preds (φ : Formula ν κ) : Set (ν × ℕ) := {p | ∃ ts, Atom.rel p.1 ts ∈ φ.atoms ∧ ts.length = p.2}

/-- The constant symbols of a formula. -/
def consts (φ : Formula ν κ) : Set κ := {c | ∃ a ∈ φ.atoms, c ∈ a.consts}

/-- The distinguished symbols of a formula. -/
def ordSyms (φ : Formula ν κ) : Set OrdSym := {o | ∃ s t, Atom.ord o s t ∈ φ.atoms}

/-- The formula has no constants, and its predicates have arity `1` or `2`. -/
def UnaryBinary (φ : Formula ν κ) : Prop :=
  φ.consts = ∅ ∧ ∀ p ∈ φ.preds, p.2 = 1 ∨ p.2 = 2

end Formula

/-- `C²[O]`: the sentences of the two-variable fragment with counting
quantifiers whose distinguished symbols are in `O`. -/
def C2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ.IsSentence ∧ φ.ordSyms ⊆ O}

/-- `FO²[O]`: the sentences of `C²[O]` without counting quantifiers. -/
def FO2 (O : Set OrdSym) : Set (Formula ν κ) := {φ | φ ∈ C2 O ∧ φ.CountingFree}

end Lax238815.Syntax
end

-- Lax238815.Semantics
section
namespace Lax238815.Semantics

open Lax238815.Syntax

/-- A structure with domain `A`, over predicate names `ν` and constant symbols
`κ`. A predicate name applied to `n` terms is read at arity `n`, so `rel P`
takes the list of its arguments. -/
structure Struct (ν κ A : Type) where
  /-- The interpretation of the predicate names, at every arity. -/
  rel : ν → List A → Prop
  /-- The interpretation of the constant symbols. -/
  const : κ → A
  /-- The interpretation of the distinguished symbols `⪯ᵢ` and `Sᵢ`. -/
  ord : OrdSym → A → A → Prop

variable {ν κ A : Type}

/-- The assignment `x ↦ a`, `y ↦ b`. -/
def asg (a b : A) : Var → A
  | .x => a
  | .y => b

namespace Struct

/-- The value of a term under an assignment. -/
def val (𝔄 : Struct ν κ A) (g : Var → A) : Term κ → A
  | .var v => g v
  | .const c => 𝔄.const c

/-- The truth of an atom under an assignment. -/
def HoldsAtom (𝔄 : Struct ν κ A) (g : Var → A) : Atom ν κ → Prop
  | .eq s t => 𝔄.val g s = 𝔄.val g t
  | .ord o s t => 𝔄.ord o (𝔄.val g s) (𝔄.val g t)
  | .rel P ts => 𝔄.rel P (ts.map (𝔄.val g))

end Struct

end Lax238815.Semantics
end

-- Lax238815.OrderedStructures
section
namespace Lax238815.OrderedStructures

open Lax238815.Syntax Lax238815.Semantics

variable {ν κ A : Type}

/-- A (non-strict) linear order on `A`. -/
structure IsLinOrd (le : A → A → Prop) : Prop where
  /-- Reflexivity. -/
  refl : ∀ a, le a a
  /-- Antisymmetry. -/
  antisymm : ∀ a b, le a b → le b a → a = b
  /-- Transitivity. -/
  trans : ∀ a b c, le a b → le b c → le a c
  /-- Totality. -/
  total : ∀ a b, le a b ∨ le b a

/-- The strict part `≺` of `⪯`. -/
def strict (le : A → A → Prop) (a b : A) : Prop := le a b ∧ ¬ le b a

/-- The successor relation of `⪯`: `b` is strictly above `a`, and no element
lies strictly between them. -/
def succOf (le : A → A → Prop) (a b : A) : Prop :=
  strict le a b ∧ ¬ ∃ c, strict le a c ∧ strict le c b

/-- A structure is ordered, with respect to the set `O` of distinguished
symbols: every `⪯ᵢ ∈ O` is a linear order, and every `Sᵢ ∈ O` is the successor
relation of some linear order on the domain, namely of `⪯ᵢ` if `⪯ᵢ ∈ O`. -/
def Ordered (O : Set OrdSym) (𝔄 : Struct ν κ A) : Prop :=
  (∀ i, OrdSym.le i ∈ O → IsLinOrd (𝔄.ord (.le i))) ∧
  (∀ i, OrdSym.succ i ∈ O → ∃ le : A → A → Prop,
    IsLinOrd le ∧ 𝔄.ord (.succ i) = succOf le ∧
      (OrdSym.le i ∈ O → le = 𝔄.ord (.le i)))

end Lax238815.OrderedStructures
end

-- Lax238815.ScottNormalForm
section
namespace Lax238815.ScottNormalForm

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ : Type}

/-- The sentence `∀x∀y χ ∧ ⋀ᵢ ∀x∃y (x ≠ y ∧ χᵢ)`. -/
def scott {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) : Formula ν κ :=
  .and (.all .x (.all .y χ))
    (Formula.bigAnd (List.ofFn fun i =>
      .all .x (.ex .y (.and (.neg (Formula.eq Term.x Term.y)) (χs i)))))

/-- `χ` and `χ₁, …, χₘ` are the conjuncts of an `FO²[O]`-sentence in Scott
normal form: they are quantifier-free, and the sentence built from them is in
`FO²[O]`, has no constants, and has only predicates of arity `1` or `2`. -/
def IsNormalForm (O : Set OrdSym) {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) :
    Prop :=
  χ.QuantifierFree ∧ (∀ i, (χs i).QuantifierFree) ∧
    scott χ χs ∈ (FO2 O : Set (Formula ν κ)) ∧ (scott χ χs).UnaryBinary

end Lax238815.ScottNormalForm
end

-- Lax238815.Types
section
namespace Lax238815.Types

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

variable {ν κ A : Type}

/-- The symbol of an atom belongs to the signature of `φ`: equality always
does, a distinguished symbol if it is in `O`, and a predicate symbol if it
occurs in `φ` with this arity. -/
def SymbolInSig (O : Set OrdSym) (φ : Formula ν κ) : Atom ν κ → Prop
  | .eq _ _ => True
  | .ord o _ _ => o ∈ O
  | .rel P ts => (P, ts.length) ∈ φ.preds

/-- The atoms over the signature of `φ` whose variables are among `V`. -/
def sigAtoms (O : Set OrdSym) (φ : Formula ν κ) (V : Set Var) : Set (Atom ν κ) :=
  {a | SymbolInSig O φ a ∧ a.consts ⊆ φ.consts ∧ a.vars ⊆ V}

/-- `tp^𝔄(a)`: the atoms in `x` over the signature of `φ` that hold at `a`. -/
def tp1 (O : Set OrdSym) (φ : Formula ν κ) (𝔄 : Struct ν κ A) (a : A) : Set (Atom ν κ) :=
  {α | α ∈ sigAtoms O φ {Var.x} ∧ 𝔄.HoldsAtom (asg a a) α}

/-- `α_φ`: the `1`-types over the signature of `φ`, that is, those realised in
finite ordered structures. -/
def oneTypes (O : Set OrdSym) (φ : Formula ν κ) : Set (Set (Atom ν κ)) :=
  {τ | ∃ (A : Type) (_ : Finite A) (_ : Nonempty A) (𝔄 : Struct ν κ A) (a : A),
    Ordered O 𝔄 ∧ τ = tp1 O φ 𝔄 a}

end Lax238815.Types
end

-- Lax238815.ProcessingLine
section
namespace Lax238815.ProcessingLine

open Lax238815.Syntax Lax238815.Semantics Lax238815.OrderedStructures

open Lax238815.Types Lax238815.ScottNormalForm

/-- The distinguished symbols with which Section 6 works after exchanging the
two orders: `⪯₁`, `⪯₂` and `S₂`. Its theorem is about `⪯₁`, `S₁` and `⪯₂`. -/
def O : Set OrdSym := {OrdSym.le 1, OrdSym.le 2, OrdSym.succ 2}

/-- The two sides `↓` (below, processed) and `↑` (above, to be processed) of a
line. -/
inductive Side
  | below
  | above

/-- The two kinds of extremal elements: `min` (leftmost) and `max`
(rightmost). -/
inductive Extreme
  | min
  | max

variable {ν κ U : Type}

/-- The data of a line: a structure on the universe of names, the domain `P`,
the distinguished element, the sets `B^{δ,η}`, and the partial witness
sets. -/
structure Line (ν κ U : Type) where
  /-- The structure `λ`; only its part on the domain matters. -/
  str : Struct ν κ U
  /-- The domain `P`. -/
  dom : Set U
  /-- The distinguished element `a`. -/
  a : U
  /-- The sets `B^{δ,η}`. -/
  B : Side → Extreme → Set U
  /-- The partial witness sets `wst^λ(b)`. -/
  wst : U → Set U

namespace Line

variable (ℓ : Line ν κ U)

end Line

end Lax238815.ProcessingLine
end

-- Lax238815.LineBound
section
namespace Lax238815.LineBound

open Lax238815.Syntax Lax238815.Types Lax238815.ScottNormalForm

open Lax238815.ProcessingLine

variable {ν κ : Type}

/-- `M = 2m(m+1)|α_φ| + 1`, for the sentence with conjuncts `χ` and
`χ₁, …, χₘ`. -/
noncomputable def boundM {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) : ℕ :=
  2 * m * (m + 1) * (oneTypes O (scott χ χs)).ncard + 1

/-- `L = 3 + m + 4(m+1)|α_φ| + 2(m+1)|α_φ|M`. -/
noncomputable def boundL {m : ℕ} (χ : Formula ν κ) (χs : Fin m → Formula ν κ) : ℕ :=
  3 + m + 4 * (m + 1) * (oneTypes O (scott χ χs)).ncard +
    2 * (m + 1) * (oneTypes O (scott χ χs)).ncard * boundM χ χs

/-- `M` and `L` are in `2^{O(|φ|)}`. -/
axiom bound_exponential : ∃ c : ℕ, ∀ {ν κ : Type} {m : ℕ} (χ : Formula ν κ)
    (χs : Fin m → Formula ν κ), IsNormalForm O χ χs →
      boundM χ χs ≤ 2 ^ (c * (scott χ χs).size) ∧
      boundL χ χs ≤ 2 ^ (c * (scott χ χs).size)

end Lax238815.LineBound
end
