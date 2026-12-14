#lang htdp/isl+

;; Fixture for check-nonterminating-report.rkt.  Not a test on its own: some
;; of its tests fail on purpose.

(require sludges)

(define (down n) (if (= n 0) 0 (down (- n 1))))

;; Pass: (down 3) makes 11 applications, so a bound of 10 runs out.
(check-nonterminating (down 3) 10)
;; Pass: a loop through an anonymous function.
(check-nonterminating ((lambda (f) (f f)) (lambda (f) (f f))))

;; Fail: (down 3) finishes within the default bound.
(check-nonterminating (down 3))
;; Fail: it finishes within exactly 11 applications.
(check-nonterminating (down 3) 11)
;; Fail: an error ends the evaluation.
(check-nonterminating (/ 1 0))
