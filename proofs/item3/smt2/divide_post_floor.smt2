(set-logic QF_NIA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun Mod () Int)
(declare-fun den () Int)
(declare-fun H () Int)
(declare-fun Q () Int)
(declare-fun rem () Int)
(declare-fun num () Int)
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
 (= H num))
(assert
 (let (($x2394 (and (<= (* Q den) num) (< num (* (+ Q 1) den)))))
(not $x2394)))
(check-sat)
