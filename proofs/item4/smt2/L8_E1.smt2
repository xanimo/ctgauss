(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun Kv () Real)
(declare-fun cK () Real)
(declare-fun dL () Real)
(declare-fun th () Real)
(declare-fun E1 () Real)
(assert
 (>= Kv 0.0))
(assert
 (<= Kv 158456325028528675187087900672.0))
(assert
 (>= cK 0.0))
(assert
 (<= cK Kv))
(assert
 (> dL (- 234.0)))
(assert
 (< dL 4.0))
(assert
 (>= th 0.0))
(assert
 (< th 1.0))
(assert
 (= E1 (- (* cK dL) th)))
(assert
 (let (($x76 (and (> E1 (- 37078780056675709993778568757249.0)) (< E1 633825300114114700748351602688.0))))
(not $x76)))
(check-sat)
