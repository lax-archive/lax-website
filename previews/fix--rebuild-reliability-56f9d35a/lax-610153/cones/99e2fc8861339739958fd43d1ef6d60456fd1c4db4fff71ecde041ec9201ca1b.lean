-- Lax dependency cone
-- Lean: v4.33.0
-- Mathlib: db584cd6d46c92f209a44c0f1c829460d327499d

import Mathlib.Data.Nat.Basic

-- Lax610153.BitTree
section
namespace Lax610153.BitTree

inductive Prog where
  | skip
  | zero
  | fst
  | snd
  | comp (f g : Prog)
  | pair (f g : Prog)
  | test (c y n : Prog)
  | loop (body : Prog)
  deriving Repr

end Lax610153.BitTree
end

-- Lax610153.BitStacks
section
namespace Lax610153.BitStacks

open Lax610153.BitTree

inductive Stack where
  | main
  | left
  | right
  | count
  deriving DecidableEq, Repr

inductive Test where
  | nonempty
  | topTrue
  deriving DecidableEq, Repr

inductive Code where
  | skip
  | push (r : Stack) (b : Bool)
  | pop (r : Stack)
  | seq (first next : Code)
  | branch (r : Stack) (test : Test) (yes no : Code)
  | iterate (body : Code) (r : Stack) (test : Test) (next : Code)
  deriving Repr

def moveBit (src dest : Stack) (b : Bool) : Code :=
  .seq (.pop src) (.push dest b)

def flipStack (src dest : Stack) : Code :=
  .iterate .skip src .nonempty (.branch src .topTrue (moveBit src dest true) (moveBit src dest false))

def clear (r : Stack) : Code :=
  .iterate .skip r .nonempty (.pop r)

def scanStep (dest : Stack) : Code :=
  .seq (.pop .count) (.branch .main .topTrue
    (.seq (moveBit .main dest true) (.seq (.push .count true) (.push .count true)))
    (moveBit .main dest false))

def scan (dest : Stack) : Code :=
  .seq (.push .count true) (.iterate .skip .count .nonempty (scanStep dest))

def dropTree : Code := .seq (scan .left) (clear .left)

def swapTrees : Code :=
  .seq (scan .left) (.seq (scan .right) (.seq (flipStack .left .main) (flipStack .right .main)))

def dupBit (b : Bool) : Code :=
  .seq (.pop .left) (.seq (.push .main b) (.push .right b))

def dupReverse : Code :=
  .iterate .skip .left .nonempty (.branch .left .topTrue (dupBit true) (dupBit false))

def copyTree : Code :=
  .seq (scan .left) (.seq dupReverse (.seq (flipStack .right .left) (flipStack .left .main)))

def loopBody (body : Code) : Code := .seq body (.pop .main)

def trueFlag : Code := .seq (.pop .main) (.seq (.pop .main) (.pop .main))

def loopScan (body : Code) : Code := .iterate (loopBody body) .main .topTrue trueFlag

def compile : Prog → Code
  | .skip => .skip
  | .zero => .seq dropTree (.push .main false)
  | .fst => .seq (.pop .main) (.seq swapTrees dropTree)
  | .snd => .seq (.pop .main) dropTree
  | .comp f g => .seq (compile f) (compile g)
  | .pair f g =>
    .seq copyTree (.seq (compile f) (.seq swapTrees (.seq (compile g) (.seq swapTrees (.push .main true)))))
  | .test c y n =>
    .seq copyTree (.seq (compile c)
      (.branch .main .topTrue (.seq dropTree (compile y)) (.seq dropTree (compile n))))
  | .loop body => .seq (loopScan (compile body)) (.pop .main)

end Lax610153.BitStacks

namespace Lax610153.BitStacks

end Lax610153.BitStacks
end
