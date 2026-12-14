#lang htdp/isl

;; Tests for check-nonterminating: passing cases in ISL.  The failing
;; cases, and BSL, are in check-nonterminating-report.rkt, since a failing
;; test cannot pass raco test.

(require sludges)

;; A loop in tail position, which runs in constant space.
(define (spin n) (spin (+ n 1)))
(check-nonterminating (spin 0))

;; A recursion that is not in tail position.
(define (deep n) (+ 1 (deep (- n 1))))
(check-nonterminating (deep 0))

;; A structural recursion on a natural number, given a negative one.
(define (fact n) (if (= n 0) 1 (* n (fact (- n 1)))))
(check-nonterminating (fact -1))

;; A generative recursion without the trivial case for this input.
(define (halve-until-one n)
  (cond
    [(= n 1) 0]
    [else (+ 1 (halve-until-one (quotient n 2)))]))
(check-nonterminating (halve-until-one 0))
(check-expect (halve-until-one 8) 3)

;; A recursion that goes through a library function: map calls tree-sum
;; from library code, which is not counted, but tree-sum's own calls are.
(define (tree-sum t) (+ 1 (foldr + 0 (map tree-sum (list t)))))
(check-nonterminating (tree-sum 0))

;; A custom bound: (fact 5) makes 22 applications, so 21 are not enough.
(check-nonterminating (fact 5) 21)
