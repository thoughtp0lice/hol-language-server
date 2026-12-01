(*@ hol.theorem +hol
def ADD_COMM theorem
*)
let ADD_COMM = prove
 (`!m n. m + n = n + m`,
  ARITH_TAC);;

(*@ hol.theorem-time +hol
def ADD_SYM theorem
*)
let ADD_SYM = time prove(`!m n. m + n = n + m`, ARITH_TAC);;

(*@ hol.theorem-rule +hol
def LEMMA theorem
def LEMMA2 theorem
*)
let LEMMA = ARITH_RULE `x + 0 = x`;;
let LEMMA2 = REAL_ARITH `&1 + &1 = &2`;;

(*@ hol.definition +hol
def DOUBLE definition
def HALF definition
def TRIPLE definition
*)
let DOUBLE = new_definition `DOUBLE n = 2 * n`;;
let HALF = define `HALF n = n DIV 2`;;
let TRIPLE = new_basic_definition `TRIPLE = \n. 3 * n`;;

(*@ hol.recursive-definition +hol
def FACT definition
*)
let FACT = new_recursive_definition num_RECURSION
  `(FACT 0 = 1) /\ (!n. FACT (SUC n) = SUC n * FACT n)`;;

(*@ hol.term +hol
def t term
*)
let t = `x + 1`;;

(*@ hol.term-hides-code +hol
def t term
def z other
*)
let t = `a ;; let y (* " b`;;
let z = 1;;

(*@ hol.term-in-string +hol
def s other
def z other
*)
let s = "`";;
let z = 1;;

(*@ hol.loads +hol
dep arith.ml
dep Library/words.ml
dep Multivariate/vectors.ml
*)
needs "arith.ml";;
loads "Library/words.ml";;
loadt "Multivariate/vectors.ml";;

(*@ hol.loads-in-comment-and-string +hol
def s other
dep real.ml
*)
(* needs "a.ml";; *)
let s = "needs \"b.ml\";;";;
needs "real.ml";;

(*@ hol.uppercase-value +hol
def CONJ_TAC' other
def MY_TAC other
*)
let CONJ_TAC' = CONJ_TAC;;
let MY_TAC (asl, w) = ALL_TAC (asl, w);;

(*@ hol.operator-value +hol
def THEN' other
*)
let (THEN') = fun t1 t2 -> t1 THEN t2;;

(*@ hol.kernel-module +hol
module Hol
def Hol.mk_type other
def Hol.dest_type other
def after other
*)
module Hol = struct
  let mk_type x = x
  let dest_type x = x
end;;
let after = 0;;

(*@ hol.parse-as-infix +hol
def ++ other
*)
parse_as_infix("++", (16, "right"));;
let (++) x y = x + y;;
