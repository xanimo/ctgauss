(set-logic QF_NIA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun Wp () Int)
(declare-fun G () Int)
(declare-fun Mod () Int)
(declare-fun E () Int)
(declare-fun P () Int)
(declare-fun r () Int)
(declare-fun rem () Int)
(assert
 (>= Wp 16))
(assert
 (>= G 1))
(assert
 (= Mod (* G Wp)))
(assert
 (>= E 1))
(assert
 (>= P 0))
(assert
 (= E 1))
(assert
 (= P 0))
(assert
 (= r 0))
(assert
 (= rem 0))
(assert
 (let (($x8193 (>= r 0)))
(let (($x2937 (>= rem 0)))
(let (($x9579 (and (<= (* r r) P) (= P (+ (* r r) rem)) $x2937 (<= rem (* 2 r)) $x8193 (< r E))))
(not $x9579)))))
(check-sat)
