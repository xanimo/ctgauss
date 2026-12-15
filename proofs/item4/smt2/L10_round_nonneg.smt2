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
 (> ?x14 (- (/ 4194305.0 1427247692705959881058285969449495136382746624.0)))))
(assert
 (let ((?x14 (- rho u)))
 (< ?x14 (/ 1.0 1427247692705959881058285969449495136382746624.0))))
(assert
 (let ((?x138 (+ u (/ 1.0 2.0))))
 (let ((?x60 (to_real M)))
 (<= ?x60 ?x138))))
(assert
 (let ((?x60 (to_real M)))
 (let ((?x72 (+ ?x60 1.0)))
 (let ((?x138 (+ u (/ 1.0 2.0))))
 (< ?x138 ?x72)))))
(assert
 (>= (- (+ u (/ 1.0 2.0)) (to_real M)) (/ 4194305.0 1427247692705959881058285969449495136382746624.0)))
(assert
 (>= (- (+ (to_real M) 1.0) (+ u (/ 1.0 2.0))) (/ 4194305.0 1427247692705959881058285969449495136382746624.0)))
(assert
 (let ((?x100 (+ rho (/ 1.0 2.0))))
 (let ((?x34 (to_real Mo)))
 (<= ?x34 ?x100))))
(assert
 (let ((?x100 (+ rho (/ 1.0 2.0))))
 (< ?x100 (+ (to_real Mo) 1.0))))
(assert
 (let (($x66 (= Mo M)))
(not $x66)))
(check-sat)
