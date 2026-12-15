(set-logic QF_NRA)
; benchmark generated from python API
(set-info :status unknown)
(declare-fun z () Real)
(declare-fun w () Real)
(declare-fun c1 () Real)
(declare-fun c2 () Real)
(declare-fun c3 () Real)
(declare-fun c4 () Real)
(declare-fun c5 () Real)
(declare-fun c6 () Real)
(assert
 (>= z 0.0))
(assert
 (< z (/ 1.0 5.0)))
(assert
 (>= w 0.0))
(assert
 (< w (/ 1.0 25.0)))
(assert
 (>= c1 0.0))
(assert
 (< c1 (/ 25.0 24.0)))
(assert
 (>= c2 0.0))
(assert
 (<= c2 (/ 14474011154664524427946373126085988481658748083205070504932198000989141204992.0 130578050229454590837195304507258072196883291749003319637267850339412689208984375.0)))
(assert
 (>= c3 0.0))
(assert
 (< c3 (* z (/ 9.0 25.0))))
(assert
 (>= c4 0.0))
(assert
 (<= c4 (* (* z w) (/ 25.0 12.0))))
(assert
 (>= c5 0.0))
(assert
 (< c5 z))
(assert
 (>= c6 0.0))
(assert
 (< c6 1.0))
(assert
 (let (($x99 (and (>= (+ (+ (+ (+ (+ c1 c2) c3) c4) c5) c6) 0.0) (< (+ (+ (+ (+ (+ c1 c2) c3) c4) c5) c6) (/ 811479618833405367214325522604106169505649838988028286929470522948299624607666437.0 348208133945212242232520812019354859191688777997342185699380934238433837890625000.0)))))
(not $x99)))
(check-sat)
