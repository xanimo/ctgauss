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
(declare-fun rad () Int)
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
 (let (($x8193 (>= r 0)))
 (let (($x2937 (>= rem 0)))
 (and (<= (* r r) P) (= P (+ (* r r) rem)) $x2937 (<= rem (* 2 r)) $x8193 (< r E)))))
(assert
 (= P rad))
(assert
 (= E G))
(assert
 (let (($x4433 (and (<= (* r r) rad) (< rad (* (+ r 1) (+ r 1))) (< r G))))
(not $x4433)))
(check-sat)
