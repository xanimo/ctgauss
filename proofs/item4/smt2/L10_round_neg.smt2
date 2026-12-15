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
 (let ((?x129 (- u (/ 1.0 2.0))))
 (let ((?x60 (to_real M)))
 (let ((?x66 (- ?x60 1.0)))
 (< ?x66 ?x129)))))
(assert
 (let ((?x60 (to_real M)))
 (let ((?x129 (- u (/ 1.0 2.0))))
 (<= ?x129 ?x60))))
(assert
 (>= (- (- u (/ 1.0 2.0)) (- (to_real M) 1.0)) (/ 4194305.0 1427247692705959881058285969449495136382746624.0)))
(assert
 (>= (- (to_real M) (- u (/ 1.0 2.0))) (/ 4194305.0 1427247692705959881058285969449495136382746624.0)))
(assert
 (let ((?x153 (- rho (/ 1.0 2.0))))
 (< (- (to_real Mo) 1.0) ?x153)))
(assert
 (let ((?x34 (to_real Mo)))
 (let ((?x153 (- rho (/ 1.0 2.0))))
 (<= ?x153 ?x34))))
(assert
 (let (($x142 (= Mo M)))
(not $x142)))
(check-sat)
