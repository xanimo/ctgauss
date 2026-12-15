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
(declare-fun d () Int)
(declare-fun remA () Int)
(declare-fun trial () Int)
(declare-fun geS () Int)
(declare-fun remB () Int)
(declare-fun r2 () Int)
(declare-fun P2 () Int)
(declare-fun E2 () Int)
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
 (let (($x2226 (<= d 3)))
 (let (($x497 (>= d 0)))
 (and $x497 $x2226))))
(assert
 (let ((?x450 (* 2 E)))
 (<= ?x450 G)))
(assert
 (= remA (+ (* 4 rem) d)))
(assert
 (= trial (+ (* 4 r) 1)))
(assert
 (= geS (ite (>= remA trial) 1 0)))
(assert
 (= remB (ite (= geS 1) (- remA trial) remA)))
(assert
 (= r2 (+ (* 2 r) geS)))
(assert
 (= P2 (+ (* 4 P) d)))
(assert
 (let ((?x450 (* 2 E)))
 (= E2 ?x450)))
(assert
 (let (($x8458 (>= r2 0)))
(let (($x9226 (>= remB 0)))
(let (($x10099 (and (<= (* r2 r2) P2) (= P2 (+ (* r2 r2) remB)) $x9226 (<= remB (* 2 r2)) $x8458 (< r2 E2))))
(not $x10099)))))
(check-sat)
