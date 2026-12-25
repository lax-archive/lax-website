-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Computability.TuringMachine.Computable
import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.Bits
import Mathlib.Data.Set.Card
import Mathlib.Data.Set.Lattice
import Mathlib.Logic.Function.Basic

-- Lax434930.PolynomialTime
section
namespace Lax434930.PolynomialTime

/-- A finite binary string. -/
abbrev Word := List Bool

end Lax434930.PolynomialTime
end

-- Lax434930.Certificates
section
namespace Lax434930.Certificates

open PolynomialTime

/-- A self-delimiting encoding of the first string, followed by the second. -/
def pair : Word → Word → Word
  | [], y => true :: y
  | b :: x, y => false :: b :: pair x y

end Lax434930.Certificates
end

-- Lax238815.PolynomialTime
section
namespace Lax238815.PolynomialTime

open Lax434930.PolynomialTime Lax434930.Certificates

/-- The function `f` from words to words is computable in polynomial time. -/
def PolyTime {Γ Δ : Type} (f : List Γ → List Δ) : Prop :=
  Nonempty (Turing.TM2ComputableInPolyTime id id f)

/-- A nondeterministic polynomial-time procedure. -/
structure Procedure where
  /-- The function applied to the input paired with the guessed bits. -/
  compute : Word → Word
  /-- The function is computable in polynomial time. -/
  polyTime : PolyTime compute
  /-- The bound on the number of guessed bits. -/
  bound : Polynomial ℕ

/-- `y` is a run of the procedure on the input `x`: a string of at most
`bound(|x|)` guessed bits. -/
def Procedure.IsRun (T : Procedure) (x y : Word) : Prop :=
  y.length ≤ T.bound.eval x.length

/-- The output of the run `y` on the input `x`. -/
def Procedure.output (T : Procedure) (x y : Word) : Word := T.compute (pair x y)

end Lax238815.PolynomialTime
end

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

/-- The satisfaction relation: `𝔄.Sat g φ` says that `φ` holds in `𝔄` under
the assignment `g`. -/
def Sat (𝔄 : Struct ν κ A) : (Var → A) → Formula ν κ → Prop
  | _, .verum => True
  | g, .atom a => 𝔄.HoldsAtom g a
  | g, .neg φ => ¬ 𝔄.Sat g φ
  | g, .and φ ψ => 𝔄.Sat g φ ∧ 𝔄.Sat g ψ
  | g, .or φ ψ => 𝔄.Sat g φ ∨ 𝔄.Sat g ψ
  | g, .ex v φ => ∃ a, 𝔄.Sat (Function.update g v a) φ
  | g, .all v φ => ∀ a, 𝔄.Sat (Function.update g v a) φ
  | g, .exGe n v φ =>
      ∃ s : Finset A, s.card = n ∧ ∀ a ∈ s, 𝔄.Sat (Function.update g v a) φ

/-- `𝔄 ⊨ φ`: the formula holds under every assignment. -/
def Models (𝔄 : Struct ν κ A) (φ : Formula ν κ) : Prop := ∀ g : Var → A, 𝔄.Sat g φ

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

/-- `φ` has a finite ordered model. -/
def FinSat (O : Set OrdSym) (φ : Formula ν κ) : Prop :=
  ∃ (A : Type) (_ : Finite A) (_ : Nonempty A) (𝔄 : Struct ν κ A),
    Ordered O 𝔄 ∧ 𝔄.Models φ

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

/-- `φ` is an `FO²[O]`-sentence in Scott normal form. -/
def InNormalForm (O : Set OrdSym) (φ : Formula ν κ) : Prop :=
  ∃ (m : ℕ) (χ : Formula ν κ) (χs : Fin m → Formula ν κ),
    IsNormalForm O χ χs ∧ φ = scott χ χs

end Lax238815.ScottNormalForm
end

-- Lax238815.SentenceCodes
section
namespace Lax238815.SentenceCodes

open Lax434930.PolynomialTime Lax238815.Syntax

/-- The tokens of which the code of a formula consists. -/
inductive Token
  | verum
  | neg
  | and
  | or
  | ex
  | all
  | exGe
  | x
  | y
  | const
  | eq
  | le
  | succ
  | rel
  | zero
  | one
  | stop

/-- The number of a token. -/
def Token.index : Token → ℕ
  | .verum => 0
  | .neg => 1
  | .and => 2
  | .or => 3
  | .ex => 4
  | .all => 5
  | .exGe => 6
  | .x => 7
  | .y => 8
  | .const => 9
  | .eq => 10
  | .le => 11
  | .succ => 12
  | .rel => 13
  | .zero => 14
  | .one => 15
  | .stop => 16

/-- A token as five bits: its number in binary, most significant bit first. -/
def Token.bits (t : Token) : Word := [4, 3, 2, 1, 0].map fun i => t.index.testBit i

/-- A number: its binary digits, the least significant one first, and the stop
token. -/
def numTokens (n : ℕ) : List Token :=
  (Nat.bits n).map (fun b => if b then Token.one else Token.zero) ++ [Token.stop]

/-- The token of a variable. -/
def varToken : Var → Token
  | .x => .x
  | .y => .y

/-- The tokens of a term. -/
def termTokens : Term ℕ → List Token
  | .var v => [varToken v]
  | .const c => Token.const :: numTokens c

/-- The tokens of a distinguished symbol. -/
def ordTokens : OrdSym → List Token
  | .le i => Token.le :: numTokens i
  | .succ i => Token.succ :: numTokens i

/-- The tokens of an atom. -/
def atomTokens : Atom ℕ ℕ → List Token
  | .eq s t => Token.eq :: (termTokens s ++ termTokens t)
  | .ord o s t => ordTokens o ++ (termTokens s ++ termTokens t)
  | .rel P ts => Token.rel :: (numTokens P ++ (ts.flatMap termTokens ++ [Token.stop]))

/-- The tokens of a formula, in prefix notation. -/
def tokens : Formula ℕ ℕ → List Token
  | .verum => [Token.verum]
  | .atom a => atomTokens a
  | .neg φ => Token.neg :: tokens φ
  | .and φ ψ => Token.and :: (tokens φ ++ tokens ψ)
  | .or φ ψ => Token.or :: (tokens φ ++ tokens ψ)
  | .ex v φ => Token.ex :: varToken v :: tokens φ
  | .all v φ => Token.all :: varToken v :: tokens φ
  | .exGe n v φ => Token.exGe :: (numTokens n ++ varToken v :: tokens φ)

/-- The code of a formula: its tokens, five bits each. -/
def code (φ : Formula ℕ ℕ) : Word := (tokens φ).flatMap Token.bits

variable {ν κ : Type}

end Lax238815.SentenceCodes
end

-- Lax238815.Scott
section
namespace Lax238815.Scott

open Lax434930.PolynomialTime

open Lax238815.Syntax Lax238815.OrderedStructures Lax238815.ScottNormalForm

open Lax238815.SentenceCodes Lax238815.PolynomialTime

/-- Fact 2.1. -/
axiom scott (O : Set OrdSym) (hO : O.Finite) :
    ∃ (T : Procedure) (c d : ℕ),
      ∀ φ : Formula ℕ ℕ, φ ∈ (FO2 O : Set (Formula ℕ ℕ)) →
        (∀ y, T.IsRun (code φ) y →
          ∃ ψ : Formula ℕ ℕ, T.output (code φ) y = code ψ ∧
            InNormalForm O ψ ∧ ψ.size ≤ c * φ.size ^ d) ∧
        (FinSat O φ ↔
          ∃ (y : Word) (ψ : Formula ℕ ℕ),
            T.IsRun (code φ) y ∧ T.output (code φ) y = code ψ ∧ FinSat O ψ)

end Lax238815.Scott
end
