(set-logic QF_NIRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun u () Real)
(declare-fun rho () Real)
(declare-fun M () Int)
(declare-fun Mo () Int)
(assert
 (>= u (/ 1.0 4.0)))
(assert
 (let ((?x14 (- rho u)))
 (> ?x14 (- (/ 2097153.0 713623846352979940529142984724747568191373312.0)))))
(assert
 (let ((?x14 (- rho u)))
 (< ?x14 (/ 1.0 713623846352979940529142984724747568191373312.0))))
(assert
 (let ((?x49 (+ u (/ 1.0 2.0))))
 (let ((?x60 (to_real M)))
 (<= ?x60 ?x49))))
(assert
 (let ((?x60 (to_real M)))
 (let ((?x99 (+ ?x60 1.0)))
 (let ((?x49 (+ u (/ 1.0 2.0))))
 (< ?x49 ?x99)))))
(assert
 (>= (- (+ u (/ 1.0 2.0)) (to_real M)) (/ 2097153.0 713623846352979940529142984724747568191373312.0)))
(assert
 (>= (- (+ (to_real M) 1.0) (+ u (/ 1.0 2.0))) (/ 2097153.0 713623846352979940529142984724747568191373312.0)))
(assert
 (let ((?x100 (+ rho (/ 1.0 2.0))))
 (let ((?x135 (to_real Mo)))
 (<= ?x135 ?x100))))
(assert
 (let ((?x100 (+ rho (/ 1.0 2.0))))
 (< ?x100 (+ (to_real Mo) 1.0))))
(assert
 (let (($x66 (= Mo M)))
(not $x66)))
(check-sat)
