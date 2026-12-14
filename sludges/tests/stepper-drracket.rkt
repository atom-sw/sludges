#lang racket/base
;; Run the stepper on programs the way DrRacket does, and check that sludges
;; changes nothing in the steps it shows.  sludges shadows #%app and
;; define-struct in every program, and the stepper is sensitive to the shape
;; of their expansion.
;;
;; DrRacket builds the module from the definitions window with the teachpack
;; as a require (expand-teaching-program), then expands it a second time
;; before stepping.  Both matter: the second expansion splices a begin in a
;; lambda body, which once broke every top-level expression.  The stepper
;; runs with its fake render settings, which DrRacket replaces with the
;; language's printer; they affect how values are displayed, not the steps.
(require rackunit
         (only-in racket/port open-output-nowhere)
         lang/run-teaching-program
         stepper/private/model
         stepper/private/model-settings
         stepper/private/shared-typed
         (only-in stepper/private/syntax-hider sstx? sstx-s))

;; The steps of program, as data: (list pre post) for each step, or
;; (list 'error message).  Compare them printed: they hold values, such as
;; symbols the stepper generates, that equal? does not compare by name.
(define (steps lang-module settings program teachpacks)
  (define results '())
  (define done (make-semaphore 0))
  (define (show x)
    (let ([x (if (sstx? x) (sstx-s x) x)])
      (if (syntax? x) (syntax->datum x) x)))
  ;; The stepped program prints the values of its expressions: discard them.
  (parameterize ([current-namespace (make-base-namespace)]
                 [current-output-port (open-output-nowhere)])
    (define next
      (expand-teaching-program (open-input-string program)
                               (lambda (src port) (read-syntax src port))
                               `(lib ,lang-module "lang")
                               teachpacks))
    ;; The stepper's annotation runs here, and can raise.
    (with-handlers ([exn:fail?
                     (lambda (e)
                       (set! results (cons (list 'error (exn-message e)) results))
                       (semaphore-post done))])
      (go (lambda (init iter)
            (init)
            (let loop ()
              (define e (next))
              (if (eof-object? e)
                  (iter eof void)
                  (iter (if (syntax? e) (expand e) e) loop))))
          (lambda () (dynamic-require ''#%htdp #f))
          (lambda (r)
            (cond
              [(Before-After-Result? r)
               (set! results
                     (cons (list (map show (Before-After-Result-pre-exps r))
                                 (map show (Before-After-Result-post-exps r)))
                           results))]
              [(Before-Error-Result? r)
               (set! results (cons (list 'error (Before-Error-Result-err-msg r)) results))]
              [(Error-Result? r)
               (set! results (cons (list 'error (Error-Result-err-msg r)) results))]
              [(eq? r 'finished-stepping) (semaphore-post done)]))
          settings)))
  (unless (sync/timeout 60 done)
    (set! results (cons (list 'error "timed out") results)))
  (reverse results))

(define sludges-teachpack '((lib "sludges.rkt" "teachpack" "htdp")))

(define program
  (string-append
   "(define (f x) (* x 2))"
   "(f (+ 1 2))"
   "(define (len l) (cond [(empty? l) 0] [else (+ 1 (len (rest l)))]))"
   "(len (list 1 2))"
   "(local [(define (g y) (+ y 1))] (g 5))"
   "(map f (list 1 2))"
   "(define-struct q [a])"
   "(q-a (make-q 3))"
   "(if (> 2 1) (f 1) 0)"))

(define (errors steps)
  (filter (lambda (s) (eq? (car s) 'error)) steps))

(for ([lang (list (list "htdp-intermediate.rkt" fake-intermediate-render-settings program)
                  (list "htdp-intermediate-lambda.rkt" fake-intermediate/lambda-render-settings
                        (string-append program "((lambda (y) (+ y 1)) 4)"))
                  (list "htdp-advanced.rkt" fake-advanced-render-settings
                        (string-append program "((lambda (y) (+ y 1)) 4)")))])
  (define-values (module settings prog) (apply values lang))
  (define with-sludges (steps module settings prog sludges-teachpack))
  (check-equal? (errors with-sludges) '() module)
  (check-equal? (format "~s" with-sludges)
                (format "~s" (steps module settings prog '()))
                module)
  ;; A typed struct, which only sludges accepts, steps to the end.
  (define typed (steps module settings "(define-struct p [(a Number)]) (p-a (make-p 3))"
                       sludges-teachpack))
  (check-equal? (errors typed) '() module)
  (check-equal? (and (pair? typed) (cadr (car (reverse typed))))
                '((define-struct p ((a Number))) 3)
                module))
