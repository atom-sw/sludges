#lang racket/base
;; The stepper does not step into a struct definition: it displays the form
;; that stepper-black-box-expr marks on it.  sludges' define-struct must keep
;; that mark, or the stepper fails on the definition ("recon-source: no
;; matching clause"), and point it at the student's form rather than the
;; native one sludges passes on.
(require rackunit
         stepper/private/syntax-property)

;; The datum each define-values defining the struct is marked with, or #f.
;; It is found by the parametric signature POf it defines: in BSL the
;; struct's functions are defined under internal names.
(define (struct-marks lang field-spec)
  (parameterize ([current-namespace (make-base-namespace)])
    (define expanded
      (expand `(module m ,lang
                 (require sludges)
                 (define-struct p ,field-spec))))
    (let loop ([stx expanded])
      (syntax-case stx ()
        [(dv ids . _)
         (and (identifier? #'dv)
              (eq? (syntax-e #'dv) 'define-values)
              (memq 'POf (syntax->datum #'ids)))
         (let ([mark (stepper-syntax-property stx 'stepper-black-box-expr)])
           (list (and mark (syntax->datum mark))))]
        [(a . b) (append (loop #'a) (loop #'b))]
        [_ '()]))))

(for* ([lang '(lang/htdp-beginner lang/htdp-beginner-abbr lang/htdp-intermediate
               lang/htdp-intermediate-lambda lang/htdp-advanced)]
       [field-spec '((a) ((a Number)))])
  (check-equal? (struct-marks lang field-spec)
                (list `(define-struct p ,field-spec))
                (format "~a ~s" lang field-spec)))
