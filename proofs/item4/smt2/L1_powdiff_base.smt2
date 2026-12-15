(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun y () Real)
(declare-fun x () Real)
(assert
 (>= x y))
(assert
 (>= y 0.0))
(assert
 (let (($x13 (>= y 0.0)))
(let (($x19 (and (<= (- x y) (* 1.0 (- x y))) $x13 (<= y x))))
(not $x19))))
(check-sat)
