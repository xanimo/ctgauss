(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun a () Real)
(assert
 (>= a 0.0))
(assert
 (< a (/ 1.0 5.0)))
(assert
 (let (($x54 (<= (/ 1.0 (- 1.0 (* a a))) (/ 25.0 24.0))))
(not $x54)))
(check-sat)
