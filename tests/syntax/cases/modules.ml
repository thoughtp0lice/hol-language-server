(*@ module.struct
module M
def M.x
*)
module M = struct let x = 1 end

(*@ module.nested
module M
def M.x
module M.N
def M.N.y
def M.z
def w
*)
module M = struct
  let x = 1
  module N = struct
    let y = 2
  end
  let z = 3
end
let w = 4

(*@ module.struct-separators
module M
def M.x
def M.y
def after
*)
module M = struct let x = 1;; let y = 2;; end;;
let after = 0

(*@ module.struct-begin-end
module M
def M.x
def M.y
*)
module M = struct
  let x = begin 1 end
  let y = 2
end

(*@ module.struct-sig-inside
module M
def M.y
def z
*)
module M = struct
  module type S = sig val x : int end
  let y = 1
end
let z = 2

(*@ module.struct-object-inside
known: the `end` of an `object` inside a struct closes the module
module M
def M.o
def M.y
def z
*)
module M = struct
  let o = object method m = 1 end
  let y = 1
end
let z = 2

(*@ module.struct-class-inside
known: the `end` of an `object` inside a struct closes the module
module M
def M.y
def z
*)
module M = struct
  class c = object end
  let y = 1
end
let z = 2

(*@ module.alias
def after
*)
module L = List
let after = 0

(*@ module.functor-sugar
module F
def F.y
*)
module F (X : S) = struct let y = X.x end

(*@ module.functor-many
known: a functor with more than one parameter is not read
module F
def F.z
*)
module F (X : S) (Y : S) = struct let z = 1 end

(*@ module.functor-expr
module F
def F.y
*)
module F = functor (X : S) -> struct let y = 1 end

(*@ module.functor-generative
known: generative functors `module G () = ...` are not read
module G
def G.y
*)
module G () = struct let y = 1 end

(*@ module.functor-result-type
module F
def F.y
*)
module F (X : S) : T = struct let y = 1 end

(*@ module.apply
def after
*)
module N = Set.Make (String)
let after = 0

(*@ module.apply-struct
known: `F (struct ... end)` is read as the body of the module being defined
def after
*)
module N = F (struct let x = 1 end)
let after = 0

(*@ module.apply-generative
known: applying a generative functor `G ()` warns
def after
*)
module N = G ()
let after = 0

(*@ module.constraint-in-definition
module M
def M.x
*)
module M : S = struct let x = 1 end

(*@ module.constraint-in-expression
module M
def M.x
*)
module M = (struct let x = 1 end : S)

(*@ module.unpack
known: `(val m : S)` warns
def after
*)
module M = (val m : S)
let after = 0

(*@ module.rec
known: `module rec` is not read
module A
def A.x
module B
def B.y
*)
module rec A : sig val x : int end = struct let x = 1 end
and B : sig val y : int end = struct let y = 2 end

(*@ module.attribute
module M
def M.x
def after
*)
module M = struct let x = 1 end [@@deprecated "no"]
let after = 0

(*@ modtype.sig
def after
*)
module type S = sig val x : int type t end
let after = 0

(*@ modtype.sig-separators
def after
*)
module type S = sig val x : int;; val y : int end
let after = 0

(*@ modtype.sig-nested
def after
*)
module type S = sig
  module M : sig val x : int end
  val y : int
end
let after = 0

(*@ modtype.spec.val modtype.spec.external modtype.spec.type modtype.spec.exception modtype.spec.class modtype.spec.class-type modtype.spec.module modtype.spec.module-functor modtype.spec.module-type modtype.spec.open modtype.spec.include modtype.spec.module-rec modtype.spec.module-alias
known: specifications inside `sig` are read as items: module and type specifications warn, `open List` is recorded, and a nested `end` closes the signature
def after
*)
module type S = sig
  val x : int
  external f : int -> int = "c_f"
  type t = A
  exception E
  class c : object method m : int end
  class type ct = object end
  module M : T
  module F (X : T) : T
  module type U
  module type V = sig end
  open List
  include T
  module rec R : T and Q : T
  module L = List
end
let after = 0

(*@ modtype.spec.substitution
def after
*)
module type S = sig
  type t
  type u := t
  module N := List
end
let after = 0

(*@ modtype.path
def after
*)
module type T = S
let after = 0

(*@ modtype.functor
known: functor module types warn
def after
*)
module type F = functor (X : S) -> S
let after = 0

(*@ modtype.arrow
def after
*)
module type F = S -> S
let after = 0

(*@ modtype.generative
known: functor module types warn
def after
*)
module type G = functor () -> S
let after = 0

(*@ modtype.with-type
def after
*)
module type T = S with type t = int and type 'a u = 'a list
let after = 0

(*@ modtype.with-module
def after
*)
module type T = S with module M = List
let after = 0

(*@ modtype.with-destructive
known: `:=` substitutions warn
def after
*)
module type T = S with type t := int and module M := List
let after = 0

(*@ modtype.with-module-type
known: `with module type` constraints warn
def after
*)
module type T = S with module type U = V
let after = 0

(*@ modtype.of
def after
*)
module type T = module type of List
let after = 0

(*@ modtype.of-in-constraint
known: `module type of` warns
def after
*)
module M : module type of List = List
let after = 0

(*@ modtype.paren
def after
*)
module type T = (S)
let after = 0

(*@ open.path
known: an `open` with no `;;` after it hides the `open` on the next line
open List
open Stdlib.Printf
def x
*)
open List
open Stdlib.Printf
let x = 1

(*@ open.in-module
module M
open List
def M.x
*)
module M = struct
  open List
  let x = 1
end

(*@ open.bang
known: `open!` is not read
open List
def x
*)
open! List
let x = 1

(*@ open.struct
known: `open struct ... end` is recorded as an open of `struct`, and its values are not read
def x
def y
*)
open struct let x = 1 end
let y = 2

(*@ open.functor-application
known: `open F (X)` is recorded as an open of `F`
def y
*)
open Set.Make (String)
let y = 2

(*@ include.path
include List
def x
*)
include List
let x = 1

(*@ include.struct
known: `include struct ... end` is recorded as an include of `struct`, and its values are not read
def x
def y
*)
include struct let x = 1 end
let y = 2

(*@ include.functor-application
known: `include F (X)` is recorded as an include of `F`
def y
*)
include Set.Make (String)
let y = 2

(*@ attribute.item
def x
*)
let x = 1 [@@deprecated "no"]

(*@ attribute.floating
def x
*)
[@@@warning "-32"]
let x = 1

(*@ attribute.infix
known: `let[@attr]` is not read
def f
*)
let[@inline] f x = x

(*@ attribute.expression
def x
*)
let x = (1 [@foo])

(*@ attribute.type
def after
*)
type t = int [@@deriving show]
let after = 0

(*@ extension.item
def y
*)
[%%ext let x = 1]
let y = 2

(*@ extension.infix-let
known: `let%ext` warns
def y
*)
let%ext x = 1
let y = 2

(*@ extension.expression
def x
*)
let x = [%ext 1]

(*@ extension.quoted
known: quoted strings `{%ext|...|}` are not read: a `"` inside one opens a string
def x
def y
*)
let x = {%ext|text " (* |}
let y = 2

(*@ extension.item-quoted
def y
*)
{%%ext|let z = 1|}
let y = 2

(*@ module.paren
module M
def M.x
*)
module M = (struct let x = 1 end)
