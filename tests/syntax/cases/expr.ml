(*@ let.rec
def f
def g
*)
let rec f x = g x and g x = f x

(*@ let.and
def a
def b
*)
let a = 1 and b = 2

(*@ let.params
def f
*)
let f x y = x + y

(*@ let.return-type
def f
*)
let f x : int = x

(*@ let.coercion
known: `:>` after the parameters is not read
def f
*)
let f x :> [ `A | `B ] = x

(*@ let.return-type-coercion
def f
*)
let f x : [ `A ] :> [ `A | `B ] = x

(*@ parameter.unit
def f
*)
let f () = 1

(*@ parameter.label
def f
*)
let f ~x = x

(*@ parameter.label-paren
def f
*)
let f ~(x) = x

(*@ parameter.label-typed
def f
*)
let f ~(x : int) = x

(*@ parameter.label-pattern
def f
*)
let f ~x:(a, b) = a + b

(*@ parameter.optional
def f
*)
let f ?x () = x

(*@ parameter.optional-default
def f
*)
let f ?(x = 1) () = x

(*@ parameter.optional-typed-default
def f
*)
let f ?(x : int = 1) () = x

(*@ parameter.optional-pattern
def f
*)
let f ?x:y () = y

(*@ parameter.optional-pattern-default
known: `?x:(pattern = default)` is not read
def f
*)
let f ?x:((a, b) = (1, 2)) () = a + b

(*@ parameter.locally-abstract
known: `(type t)` parameters are not read
def f
*)
let f (type t) (x : t) = x

(*@ parameter.locally-abstract-many
known: `(type t)` parameters are not read
def f
*)
let f (type a b) (x : a) (y : b) = x

(*@ parameter.module
known: `(module X : S)` parameters are not read, and start a module definition
def f
*)
let f (module X : S with type t = int) = X.x

(*@ items.separators-leading
def x
*)
;; ;; let x = 1

(*@ items.expression
def x
def y
*)
;; print_endline "a";;
let x = 1 ;; x + 1 ;; let y = 2

(*@ items.no-separators
def f
def g
*)
let f x =
  match x with
  | _ -> 0
let g = 1

(*@ items.let-in-first-column
def f
def g
*)
let f =
let y = 1 in
y
let g = 2

(*@ items.indented-item
def a
def b
*)
  let a = 1
  let b = 2

(*@ expr.match
def f
def g
*)
let f x = match x with
  | A -> 1
  | B -> let y = 2 in y
let g = 3

(*@ expr.function
def f
*)
let f = function A -> 1 | B -> 2

(*@ expr.fun
def f
*)
let f = fun x -> fun y -> x

(*@ expr.try
def x
*)
let x = try 1 with _ -> 2

(*@ expr.let-in
def x
def y
*)
let x = let a = 1 in let b = 2 in a + b
let y = 3

(*@ expr.let-in-and
def x
def y
*)
let x = let a = 1 and b = 2 in a + b and y = 3

(*@ expr.let-rec-in
def x
*)
let x = let rec f n = if n = 0 then 0 else f (n - 1) in f 3

(*@ expr.let-open
def x
*)
let x = let open List in length []

(*@ expr.let-module
known: `let module M = struct` inside an expression is read as a module of the file
def x
def y
*)
let x = let module M = struct let z = 1 end in M.z
let y = 2

(*@ expr.let-exception
def x
*)
let x = let exception E in 1

(*@ expr.local-open
def a
def b
def c
def d
*)
let a = List.(length [])
let b = M.[ 1 ]
let c = M.[| 1 |]
let d = M.{ f = 1 }

(*@ expr.begin-end
def x
def y
*)
let x = begin
let z = 1 in z
end
let y = 2

(*@ expr.sequence expr.if expr.while expr.for
def f
*)
let f () =
  for i = 1 to 2 do print_int i done;
  while false do () done;
  if true then () else ()

(*@ expr.assert-lazy
def x
*)
let x = lazy (assert true)

(*@ expr.record
def r
def s
*)
let r = { f = 1; g = 2 }
let s = { r with f = 3 }

(*@ expr.field-assign
def f
*)
let f r = r.x <- 1; r.(0) <- 2; r.[0]

(*@ expr.object
def o
*)
let o = object val x = 1 method m = x end

(*@ expr.object-method-call
def m
*)
let m = o#m

(*@ expr.new
def o
*)
let o = new c

(*@ expr.first-class-module
known: `(module M : S)` in an expression is read as a module definition
def m
*)
let m = (module M : S)

(*@ expr.coerce
def y
*)
let y = (x : t :> u)

(*@ letop.define
known: binding operators such as `( let* )` are not read as operator names
def let*
def and*
*)
let ( let* ) o f = Option.bind o f
let ( and* ) a b = (a, b)

(*@ letop.use
def x
def y
*)
let x = let* a = Some 1 and* b = Some 2 in Some (a + b)
let y = 3

(*@ letop.pun
def x
*)
let x = let+ a and+ b in a + b

(*@ expr.effect-handler
def run
*)
let run f = match f () with
  | effect Yield, k -> Effect.Deep.continue k ()
  | v -> v

(*@ expr.constant expr.tuple expr.constructor expr.tag expr.cons expr.list expr.array expr.prefix expr.infix expr.field expr.paren
def x
*)
let x = (1, 'c', "s", 1.0, true, (), [], [||], Some 1, `A 2, 1 :: [2], [1; 2], [| 1 |], !r, -1, -.1., (1 + 2) * 3, r.f, r.M.f)
