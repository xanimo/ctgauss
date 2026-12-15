(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun y () Real)
(declare-fun x () Real)
(declare-fun n () Real)
(declare-fun Xm () Real)
(declare-fun X () Real)
(declare-fun Y () Real)
(assert
 (>= x y))
(assert
 (>= y 0.0))
(assert
 (>= n 1.0))
(assert
 (>= Xm 0.0))
(assert
 (= X (* x Xm)))
(assert
 (>= Y 0.0))
(assert
 (<= Y X))
(assert
 (<= (- X Y) (* (* n Xm) (- x y))))
(assert
 (let (($x53 (<= (- (* x X) (* y Y)) (* (* (+ n 1.0) X) (- x y)))))
(let (($x56 (and $x53 (>= (* y Y) 0.0) (<= (* y Y) (* x X)))))
(not $x56))))
(check-sat)
