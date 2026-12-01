(*@ type.abstract
def after
*)
type t
let after = 0

(*@ type.variant
def after
*)
type t = A | B of int | C of int * string
let after = 0

(*@ type.variant-leading-bar
def after
*)
type t =
  | A
  | B of int
let after = 0

(*@ type.record
def after
*)
type r = { mutable f : int; g : 'a. 'a -> 'a; }
let after = 0

(*@ type.params
def after
*)
type ('a, 'b) t = 'a * 'b
let after = 0

(*@ type.variance
def after
*)
type +'a t = 'a list and -'a u = 'a -> unit and !'a v = V of 'a and +!'a w = W of 'a
let after = 0

(*@ type.nonrec
def after
*)
type nonrec t = t list
let after = 0

(*@ type.and
def after
*)
type t = A of u and u = B of t
let after = 0

(*@ type.constraint
def after
*)
type 'a t = 'a constraint 'a = int
let after = 0

(*@ type.private
def after
*)
type t = private int
let after = 0

(*@ type.equation-and-representation
def after
*)
type t = M.u = A | B
let after = 0

(*@ type.empty-variant
def after
*)
type t = |
let after = 0

(*@ type.gadt
def after
*)
type _ t = Int : int t | Pair : 'a t * 'b t -> ('a * 'b) t
let after = 0

(*@ type.extensible
def after
*)
type t = ..
type t += A | B of int
let after = 0

(*@ type.extensible-effect
def after
*)
type _ Effect.t += Yield : unit Effect.t
let after = 0

(*@ type.inline-record
def after
*)
type t = A of { x : int; mutable y : int }
let after = 0

(*@ type.special-constructors
def after
*)
type t = [] | (::) of int * t
let after = 0

(*@ type.poly-variant
def after
*)
type t = [ `A | `B of int ]
let after = 0

(*@ type.object
def after
*)
type t = < m : int; n : string -> unit >
let after = 0

(*@ type.first-column-let
def x
*)
type t = A
let x = 1

(*@ exception.decl
def after
*)
exception E
exception F of int * string
let after = 0

(*@ exception.alias
def after
*)
exception F = E
let after = 0

(*@ exception.inline-record
def after
*)
exception G of { x : int }
let after = 0

(*@ external.decl
def after
*)
external f : int -> int = "c_f"
external g : int -> int = "c_g" "c_g_native" [@@noalloc]
let after = 0

(*@ class.definition
def after
*)
class c = object
  val x = 1
  val mutable y = 2
  method m = x
  method private n = y
  initializer y <- 3
end
let after = 0

(*@ class.params
def after
*)
class ['a] c (x : 'a) = object method get = x end
let after = 0

(*@ class.virtual
def after
*)
class virtual c = object method virtual m : int val virtual v : int end
let after = 0

(*@ class.and
def after
*)
class a = object end and b = object end
let after = 0

(*@ class.inherit
def after
*)
class d = object (self) inherit c as super method! m = 2 val! x = 3 end
let after = 0

(*@ class.fun-let
def after
*)
class c = fun x -> let y = x in object method m = y end
let after = 0

(*@ class.first-column-let
def after
*)
class c = object
method m =
let y = 1 in y
end
let after = 0

(*@ class.type
def after
*)
class type ct = object method m : int end
let after = 0

(*@ class.constraint
def after
*)
class ['a] c = object constraint 'a = int method m : 'a = 1 end
let after = 0

(*@ class.expression-forms
def after
*)
class d = c
class e = [int] p
class f = (c : ct)
class g = c 1
class h = let open M in object end
let after = 0
