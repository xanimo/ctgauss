(set-logic QF_NIA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun beta () Int)
(declare-fun Pi () Int)
(declare-fun Pj () Int)
(declare-fun Ai () Int)
(declare-fun B () Int)
(declare-fun Bj () Int)
(declare-fun Pre () Int)
(declare-fun T1 () Int)
(declare-fun c () Int)
(declare-fun ai () Int)
(declare-fun Tail () Int)
(assert
 (>= beta 2))
(assert
 (>= Pi 1))
(assert
 (>= Pj 1))
(assert
 (>= Ai 0))
(assert
 (>= B 0))
(assert
 (>= Bj 0))
(assert
 (>= Pre 0))
(assert
 (>= T1 0))
(assert
 (let (($x41 (>= c 0)))
 (let (($x40 (= (+ (+ Pre (* (* c Pi) Pj)) Tail) (+ (* Ai B) (* (* ai Bj) Pi)))))
 (and $x40 $x41 (< c beta)))))
(assert
 (= Tail 0))
(assert
 (= Bj B))
(assert
 (let ((?x34 (+ Pre (* (* c Pi) Pj))))
(let (($x10119 (= ?x34 (* (+ Ai (* ai Pi)) B))))
(not $x10119))))
(check-sat)
