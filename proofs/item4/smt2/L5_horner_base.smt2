(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun eps () Real)
(assert
 (>= eps 0.0))
(assert
 (< eps 1.0))
(assert
 (let (($x61 (and (> (- eps) (- (/ 25.0 12.0))) (<= (- eps) 0.0))))
(not $x61)))
(check-sat)
