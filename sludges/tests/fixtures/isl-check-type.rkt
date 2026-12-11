#lang htdp/isl+

;; Fixture for check-type-report.rkt.  Not a test on its own: some of its
;; tests fail on purpose.

(require sludges)

(define-type Natural+ (one-of (enum 1) (Add1 Natural+)))
(define-struct person [(name String) (age (integer-from 0))])

;; Pass.
(check-type 5 Natural+)
(check-type (list 1 2) (ListOf (integer-from-to 1 3)))
(check-type (list (make-person "Bart" 10)) (ListOf Person))
(check-type add1 (Number -> Number))

;; Fail: the value does not have the type.
(check-type 0 Natural+)
(check-type (list 1 5) (ListOf (integer-from-to 1 3)))
(check-type 3 Person)

;; Fail: evaluating the expression raises an error.
(check-type (/ 1 0) Number)

;; check-not-type passes.
(check-not-type 0 Natural+)
(check-not-type (list 1 5) (ListOf (integer-from-to 1 3)))

;; check-not-type fails: the value has the type.
(check-not-type 5 Natural+)
(check-not-type (list (make-person "Bart" 10)) (ListOf Person))

;; check-not-type fails: an error is not a value outside the type.
(check-not-type (/ 1 0) Number)
