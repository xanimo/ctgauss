(set-logic QF_NIA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun B () Int)
(assert
 (>= B 0))
(assert
 (let (($x12273 (= (* 0 B) 0)))
(not $x12273)))
(check-sat)
