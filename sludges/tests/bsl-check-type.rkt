#lang htdp/bsl

;; Tests for check-type and check-not-type: passing cases in BSL.  The
;; failing cases are in check-type-report.rkt, since a failing test cannot
;; pass raco test.

(require sludges)

(define-type Natural+ (one-of (enum 1) (Add1 Natural+)))
(define-struct person [(name String) (age (integer-from 0))])

(check-type 5 Natural+)
(check-type (+ 2 3) (integer-from-to 1 10))
(check-type (make-person "Homer" 39) Person)
(check-type "a" (one-of Number String))

;; check-not-type: the type rejects these values.
(check-not-type 0 Natural+)
(check-not-type -3 Natural+)
(check-not-type 2.5 Natural+)
(check-not-type 11 (integer-from-to 1 10))
(check-not-type "Homer" Person)
(check-not-type 'a (one-of Number String))
