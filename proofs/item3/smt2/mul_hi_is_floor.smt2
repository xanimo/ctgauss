(set-logic QF_NIA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun M () Int)
(declare-fun ab () Int)
(declare-fun hi () Int)
(declare-fun lo () Int)
(assert
 (>= M 1))
(assert
 (>= ab 0))
(assert
 (= ab (+ lo (* hi M))))
(assert
 (>= lo 0))
(assert
 (< lo M))
(assert
 (let (($x113 (and (<= (* hi M) ab) (< ab (* (+ hi 1) M)))))
(not $x113)))
(check-sat)
