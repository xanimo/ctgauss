(set-logic QF_NIA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun Mod () Int)
(declare-fun den () Int)
(declare-fun H () Int)
(declare-fun Q () Int)
(declare-fun rem () Int)
(declare-fun bit () Int)
(declare-fun rem1 () Int)
(declare-fun ge () Int)
(declare-fun rem2 () Int)
(declare-fun Q2 () Int)
(declare-fun H2 () Int)
(assert
 (>= Mod 2))
(assert
 (>= den 1))
(assert
 (let ((?x12192 (* 2 den)))
 (< ?x12192 Mod)))
(assert
 (>= H 0))
(assert
 (>= Q 0))
(assert
 (let (($x2937 (>= rem 0)))
 (let (($x286 (= (+ (* Q den) rem) H)))
 (and $x286 $x2937 (< rem den)))))
(assert
 (or (= bit 0) (= bit 1)))
(assert
 (= rem1 (+ (* 2 rem) bit)))
(assert
 (= ge (ite (>= rem1 den) 1 0)))
(assert
 (= rem2 (ite (= ge 1) (- rem1 den) rem1)))
(assert
 (= Q2 (+ (* 2 Q) ge)))
(assert
 (= H2 (+ (* 2 H) bit)))
(assert
 (let (($x6612 (= ge 1)))
(let (($x1559 (=> $x6612 (and (>= (- rem1 den) 0) (< (- rem1 den) Mod)))))
(not $x1559))))
(check-sat)
