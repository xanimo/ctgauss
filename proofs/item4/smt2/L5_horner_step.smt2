(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun d () Real)
(declare-fun w () Real)
(declare-fun phi () Real)
(declare-fun eps () Real)
(assert
 (> d (- (/ 25.0 12.0))))
(assert
 (<= d 0.0))
(assert
 (>= w 0.0))
(assert
 (< w (/ 1.0 25.0)))
(assert
 (>= phi 0.0))
(assert
 (< phi 1.0))
(assert
 (>= eps 0.0))
(assert
 (< eps 1.0))
(assert
 (let (($x37 (and (> (- (- (* d w) phi) eps) (- (/ 25.0 12.0))) (<= (- (- (* d w) phi) eps) 0.0))))
(not $x37)))
(check-sat)
