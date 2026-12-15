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
(declare-fun c () Int)
(declare-fun ai () Int)
(declare-fun Tail () Int)
(declare-fun rold () Int)
(declare-fun bj () Int)
(declare-fun t () Int)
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
 (let (($x41 (>= c 0)))
 (let (($x40 (= (+ (+ Pre (* (* c Pi) Pj)) Tail) (+ (* Ai B) (* (* ai Bj) Pi)))))
 (and $x40 $x41 (< c beta)))))
(assert
 (and (and (>= ai 0) (< ai beta)) (and (>= bj 0) (< bj beta)) (and (>= rold 0) (< rold beta))))
(assert
 (= Tail (+ (* (* rold Pi) Pj) T1)))
(assert
 (= t (+ (+ c (* ai bj)) rold)))
(assert
 (let (($x62 (>= t 0)))
(let (($x65 (and $x62 (< t (* beta beta)))))
(not $x65))))
(check-sat)
