(set-logic QF_NIRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun u () Real)
(declare-fun rho () Real)
(declare-fun Mo () Int)
(declare-fun Mc () Int)
(declare-fun Me () Int)
(declare-fun Mn () Int)
(assert
 (>= u 0.0))
(assert
 (< u (/ 1.0 4.0)))
(assert
 (>= rho 0.0))
(assert
 (< rho (/ 1.0 2.0)))
(assert
 (let ((?x169 (+ rho (/ 1.0 2.0))))
 (let ((?x135 (to_real Mo)))
 (<= ?x135 ?x169))))
(assert
 (let ((?x169 (+ rho (/ 1.0 2.0))))
 (< ?x169 (+ (to_real Mo) 1.0))))
(assert
 (let ((?x153 (- rho (/ 1.0 2.0))))
 (< (- (to_real Mc) 1.0) ?x153)))
(assert
 (let ((?x46 (to_real Mc)))
 (let ((?x153 (- rho (/ 1.0 2.0))))
 (<= ?x153 ?x46))))
(assert
 (let ((?x158 (+ u (/ 1.0 2.0))))
 (let ((?x162 (to_real Me)))
 (<= ?x162 ?x158))))
(assert
 (let ((?x158 (+ u (/ 1.0 2.0))))
 (< ?x158 (+ (to_real Me) 1.0))))
(assert
 (let ((?x129 (- u (/ 1.0 2.0))))
 (< (- (to_real Mn) 1.0) ?x129)))
(assert
 (let ((?x170 (to_real Mn)))
 (let ((?x129 (- u (/ 1.0 2.0))))
 (<= ?x129 ?x170))))
(assert
 (let (($x178 (and (= Mo 0) (= Mc 0) (= Me 0) (= Mn 0))))
(not $x178)))
(check-sat)
