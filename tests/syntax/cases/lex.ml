(*@ lex.comment.nested
def x
*)
(* a (* b *) c *) let x = 1

(*@ lex.comment.doc
def x
*)
(** A doc comment. *)
let x = 1

(*@ lex.comment.string
known: a string inside a comment does not hide a `*)` in it
def x
def y
*)
(* "*)" *) let x = 1
let y = 2

(*@ lex.comment.quoted-string
known: a quoted string inside a comment does not hide a `*)` in it
def x
def y
*)
(* {|*)|} *) let x = 1
let y = 2

(*@ lex.comment.char
def x
*)
(* '"' *) let x = 1

(*@ lex.comment.unclosed-in-string
def s
def y
*)
let s = "(*"
let y = 2

(*@ lex.blank.crlf +crlf
def x
def y
*)
let x = 1
let y = 2

(*@ lex.blank.tab
def x
def y
*)
let	x =	1
let y = 2

(*@ lex.ident.underscore-prime-digit
def _x
def x'
def x_1
*)
let _x = 1 and x' = 2 and x_1 = 3

(*@ lex.ident.latin1
known: a name starting with a Latin-1 letter is cut after that letter
def été
def caféine
*)
let été = 1
let caféine = 2

(*@ lex.ident.raw
known: raw identifiers such as `\#match` are not read
def match
def after
*)
let \#match = 1
let after = 0

(*@ lex.int
def a
def b
def c
def d
def e
def f
def g
*)
let a = 0x1F and b = 0o17 and c = 0b101 and d = 1_000 and e = 1l and f = 2L and g = 3n

(*@ lex.float
def a
def b
def c
def d
*)
let a = 1. and b = 1.5e-3 and c = 0x1p4 and d = 1_0.0_1

(*@ lex.char
def a
def b
def c
def d
def e
def f
def g
*)
let a = 'x' and b = '\'' and c = '\\' and d = '\065' and e = '\x41' and f = '\o101' and g = ' '

(*@ lex.char.quotes
def a
def b
def c
*)
let a = '"' and b = '`' and c = '('

(*@ lex.char.typevar
def f
def g
*)
let f (x : 'a) (y : 'b) = x
let g = 1

(*@ lex.string.escapes
def s
def t
def u
*)
let s = "a\"b\\" and t = "\u{1F600}" and u = "line\
   continued"

(*@ lex.string.code-inside
def s
def z
*)
let s = "let y = 1;; (* x"
let z = 2

(*@ lex.string.multiline
def s
def z
*)
let s = "a
let y = 1
"
let z = 2

(*@ lex.string.quoted
known: quoted strings `{|...|}` are not read: a `"` inside one opens a string
def s
def t
*)
let s = {|a " b (* c|}
let t = 1

(*@ lex.string.quoted-id
known: quoted strings `{id|...|id}` are not read: a `"` inside one opens a string
def s
def t
*)
let s = {foo|a |} " |foo}
let t = 1

(*@ lex.operator.infix
def <+>
def |>>
*)
let ( <+> ) a b = a + b and ( |>> ) x f = f x

(*@ lex.operator.prefix
def !!
def ~~
*)
let ( !! ) x = x and ( ~~ ) x = x

(*@ lex.operator.star
def *
def **
def *.
*)
let ( * ) a b = a and ( ** ) a b = a and ( *. ) a b = a

(*@ lex.operator.keyword
def mod
def lsl
def or
*)
let ( mod ) a b = a and ( lsl ) a b = a and ( or ) a b = a

(*@ lex.operator.hash
def ##
*)
let ( ## ) a b = a

(*@ lex.linenum
def x
*)
# 10 "other.ml"
let x = 1

(*@ lex.ident.keyword-prime
module M
def M.end'
def M.y
def z
*)
module M = struct
  let end' = 1
  let y = end'
end
let z = 2

(*@ lex.ident.keyword-inside
def letter
def module_name
def x
*)
let letter = 1
let module_name = 2
let x = letter
