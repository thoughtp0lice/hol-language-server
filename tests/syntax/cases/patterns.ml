(*@ patterns.var
def x
*)
let x = 1

(*@ patterns.any
def y
*)
let _ = 1
let y = 2

(*@ patterns.unit
def y
*)
let () = ()
let y = 2

(*@ patterns.constant
known: a constant pattern warns
def y
*)
let 1 = 1
let y = 2

(*@ patterns.char-range
known: a character range pattern warns
def y
*)
let 'a' .. 'z' = 'b'
let y = 2

(*@ patterns.alias
known: the name after `as` is not recorded
def a
def b
def p
*)
let (a, b) as p = (1, 2)

(*@ patterns.paren
def x
*)
let (x) = 1

(*@ patterns.constraint
def x
*)
let (x : int) = 1

(*@ patterns.or
known: or-patterns are not read
def x
*)
let (`A x | `B x) = `A 1

(*@ patterns.constructor
known: HOL Light names values in capitals (`let MY_TAC (asl, w) = ...`), so a constructor pattern is read as a function named by the constructor
def x
*)
let Some x = Some 1

(*@ patterns.constructor-qualified
known: HOL Light names values in capitals (`let MY_TAC (asl, w) = ...`), so a constructor pattern is read as a function named by the constructor
def z
*)
let M.C z = M.C 1

(*@ patterns.constructor-tuple
known: HOL Light names values in capitals (`let MY_TAC (asl, w) = ...`), so a constructor pattern is read as a function named by the constructor
def a
def b
*)
let Some (a, b) = Some (1, 2)

(*@ patterns.constructor-type
known: `C (type a) (x : a)` is not read
def x
*)
let C (type a) (x : a) = c

(*@ patterns.tag
known: a backquote opens a HOL term, so a polymorphic variant tag hides the code after it
def x
*)
let `A x = `A 1

(*@ patterns.typeconstr
known: `#t` patterns are not read
def v
*)
let (#t as v) = `A

(*@ patterns.tuple
def a
def b
def c
*)
let a, b, c = 1, 2, 3

(*@ patterns.record
def f
def h
*)
let { f; g = h } = r

(*@ patterns.record-wildcard
def f
*)
let { f; _ } = r

(*@ patterns.record-typed
def f
def g
*)
let { f : int; g } = r

(*@ patterns.record-qualified
def x
*)
let { M.f = x; _ } = r

(*@ patterns.list
def a
def b
*)
let [a; b] = [1; 2]

(*@ patterns.list-trailing
def a
*)
let [a;] = [1]

(*@ patterns.cons
def a
def rest
*)
let a :: rest = [1]

(*@ patterns.array
def a
def b
*)
let [| a; b |] = [| 1; 2 |]

(*@ patterns.lazy
known: `lazy` is read as a name
def x
*)
let lazy x = lazy 1

(*@ patterns.local-open
known: `M.(p)` is read as a name `M.`
def w
*)
let M.(C w) = M.(C 1)

(*@ patterns.local-open-list
known: `M.[p]` is read as a name `M.`
def w
*)
let M.[w] = [1]

(*@ patterns.labeled-tuple
known: labeled tuple patterns `~x, ~y` are not read
def x
def y
*)
let ~x, ~y = ~x:1, ~y:2

(*@ patterns.module
known: `(module X : S)` parameters are not read, and start a module definition
def f
*)
let f (module X : S) = X.x

(*@ patterns.exception
def f
*)
let f g = match g () with exception Not_found -> 0 | v -> v

(*@ patterns.effect
def f
*)
let f g = match g () with effect (E n), k -> continue k n | v -> v

(*@ names.value-path
def x
def y
*)
let x = List.length []
let y = Stdlib.( + ) 1 2

(*@ types.var types.arrow
def f
*)
let f : 'a -> 'a = fun x -> x

(*@ types.any
def x
*)
let x : _ list = []

(*@ types.arrow-labeled
def f
*)
let f : x:int -> ?y:int -> unit -> int = fun ~x ?(y = 0) () -> x + y

(*@ types.tuple
def p
*)
let p : int * string = (1, "a")

(*@ types.constr-app
def l
*)
let l : (int, string) Hashtbl.t = Hashtbl.create 1

(*@ types.extended-path names.extended-module-path
def s
*)
let s : Set.Make(String).t = S.empty

(*@ types.alias
known: `as 'a` in a type is not read
def f
*)
let f : ('a -> 'a as 'b) = fun x -> x

(*@ types.poly-variant
known: a backquote opens a HOL term, so a polymorphic variant tag hides the code after it
def v
def w
def u
*)
let v : [ `A | `B of int ] = `A
let w : [> `A ] = `A
let u : [< `A | `B > `A ] = `A

(*@ types.object
def m
*)
let m : < m : int; .. > -> int = fun o -> o#m

(*@ types.class
def f
*)
let f : #c -> unit = fun _ -> ()

(*@ types.poly let.poly
def id
*)
let id : 'a. 'a -> 'a = fun x -> x

(*@ types.locally-abstract
def f
*)
let f : type a. a list -> int = fun l -> List.length l

(*@ types.package
known: `(module S)` in a type is read as a module definition
def m
*)
let m : (module S) option = None

(*@ types.paren
def f
*)
let f : (int -> int) list = []
