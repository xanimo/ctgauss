(set-logic QF_NIA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun beta () Int)
(declare-fun Pi () Int)
(declare-fun Pj () Int)
(declare-fun Ai () Int)
(declare-fun B () Int)
(declare-fun Bj () Int)
(declare-fun Pre () Int)
(declare-fun T1 () Int)
(declare-fun Tail () Int)
(declare-fun c () Int)
(declare-fun ai () Int)
(assert
 (>= beta 2))
(assert
 (>= Pi 1))
(assert
 (>= Pj 1))
(assert
 (>= Ai 0))
(assert
 (>= B 0))
(assert
 (>= Bj 0))
(assert
 (>= Pre 0))
(assert
 (>= T1 0))
(assert
 (= Pj 1))
(assert
 (= Bj 0))
(assert
 (let ((?x36 (* Ai B)))
 (= (+ Pre Tail) ?x36)))
(assert
 (let (($x41 (>= c 0)))
(let (($x40 (= (+ (+ Pre (* (* c Pi) Pj)) Tail) (+ (* Ai B) (* (* ai Bj) Pi)))))
(let (($x43 (and $x40 $x41 (< c beta))))
(let (($x372 (= c 0)))
(let (($x1088 (=> $x372 $x43)))
(not $x1088)))))))
(check-sat)
