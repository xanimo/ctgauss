(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun u () Real)
(declare-fun r () Real)
(declare-fun e1 () Real)
(declare-fun rho () Real)
(assert
 (>= u 0.0))
(assert
 (>= r 0.0))
(assert
 (= (* r r) (+ (* u u) e1)))
(assert
 (> e1 (- (/ 1.0 2854495385411919762116571938898990272765493248.0))))
(assert
 (< e1 (/ 1.0 2854495385411919762116571938898990272765493248.0)))
(assert
 (<= rho r))
(assert
 (< r (+ rho (/ 1.0 340282366920938463463374607431768211456.0))))
(assert
 (>= u (/ 1.0 4.0)))
(assert
 (let (($x77 (and (> (- rho u) (- (/ 2097153.0 713623846352979940529142984724747568191373312.0))) (< (- rho u) (/ 1.0 713623846352979940529142984724747568191373312.0)))))
(not $x77)))
(check-sat)
