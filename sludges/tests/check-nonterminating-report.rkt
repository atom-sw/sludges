#lang racket/base

;; Tests for check-nonterminating, run both the way raco test runs them and
;; the way DrRacket does, with the teaching languages' violation reporter.
;; See check-error-report.rkt for the setup.  Also checks that the form is
;; not available in BSL and BSL+.

(require rackunit
         racket/runtime-path)

(define-runtime-path fixture "fixtures/isl-check-nonterminating.rkt")

;; Run the fixture's tests in a fresh namespace, with the teaching
;; languages' reporter installed when drracket? is true.  Return the number
;; of tests that passed and each failure: the value the computation
;; finished with, or 'error.  The test engine's structs belong to the fresh
;; namespace, so they are read here.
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
        [((te 'satisfied-failed?) reason)
         (list ((te 'satisfied-failed-actual) reason)
               ((te 'satisfied-failed-name) reason))]
        [((te 'unexpected-error?) reason) 'error]
        [else reason]))
    (values (length ((te 'test-object-successful-tests) to))
            (map (lambda (c) (describe ((te 'failed-check-reason) c)))
                 (reverse ((te 'test-object-failed-checks) to))))))

(for ([drracket? (in-list '(#f #t))])
  (let-values ([(passed failures) (run drracket?)])
    (check-equal? passed 2)
    (check-equal? failures
                  '((0 "nontermination: the evaluation finished within 100000 function calls")
                    (0 "nontermination: the evaluation finished within 11 function calls")
                    error))))

;; In BSL and BSL+, check-nonterminating is a name the language does not
;; have.
(for ([lang (in-list '(lang/htdp-beginner lang/htdp-beginner-abbr))])
  (check-exn #rx"check-nonterminating: this function is not defined"
             (lambda ()
               (parameterize ([current-namespace (make-base-namespace)])
                 (expand `(module m ,lang
                            (require sludges)
                            (check-nonterminating 1)))))))
