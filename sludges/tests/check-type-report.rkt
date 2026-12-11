#lang racket/base

;; Tests for check-type and check-not-type, run both the way raco test runs them, where a
;; violation raises, and the way DrRacket does, where a violation is only
;; logged.  Each must fail on a wrongly typed value either way, without
;; logging a violation.  See check-error-report.rkt for the setup.

(require rackunit
         racket/runtime-path)

(define-runtime-path fixture "fixtures/isl-check-type.rkt")

;; Run the fixture's tests in a fresh namespace, with the teaching
;; languages' reporter installed when drracket? is true.  Return the number
;; of tests that passed, each failure as the signature name of a mistyped
;; value or 'error for an error, and the logged violations.  The test
;; engine's structs belong to the fresh namespace, so they are read here.
(define (run drracket?)
  (parameterize ([current-namespace (make-base-namespace)])
    (define (te name) (dynamic-require 'test-engine/test-engine name))
    (when drracket?
      ((dynamic-require 'deinprogramm/signature/signature 'signature-violation-proc)
       (dynamic-require 'test-engine/syntax 'report-signature-violation!)))
    (dynamic-require fixture #f)
    (define to ((te 'run-tests!)))
    (define (describe reason)
      (cond
        [((te 'satisfied-failed?) reason) ((te 'satisfied-failed-name) reason)]
        [((te 'unexpected-error?) reason) 'error]
        [else reason]))
    (values (length ((te 'test-object-successful-tests) to))
            (map (lambda (c) (describe ((te 'failed-check-reason) c)))
                 (reverse ((te 'test-object-failed-checks) to)))
            ((te 'test-object-signature-violations) to))))

(for ([drracket? (in-list '(#f #t))])
  (let-values ([(passed failures violations) (run drracket?)])
    (check-equal? passed 6)
    (check-equal? failures
                  '("Natural+" "(ListOf (integer-from-to 1 3))" "Person" error
                    "(not Natural+)" "(not (ListOf Person))" error))
    (check-equal? violations '())))
