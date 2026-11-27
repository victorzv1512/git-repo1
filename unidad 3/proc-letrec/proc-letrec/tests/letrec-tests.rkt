#lang racket

;; Pruebas de letrec como azúcar: el parser, la regla de transformación y los
;; programas de la hoja

(require rackunit
         "../ast.rkt"
         "../parser.rkt"
         "../desugar.rkt"
         "../vals.rkt"
         "../main.rkt")

;; parser

(check-equal? (parse "letrec f(x) = x in (f 1)")
              (letrec-exp 'f 'x (var-exp 'x) (call-exp (var-exp 'f) (const-exp 1)))
              "letrec Identifier (Identifier) = Expression in Expression")

(check-equal? (parse "let letrecx = 1 in letrecx")
              (let-exp 'letrecx (const-exp 1) (var-exp 'letrecx))
              "letrec es palabra reservada, letrecx es un nombre")

;; desugar: una regla de transformación, una prueba

(check-equal? (desugar (parse "letrec f(x) = x in 5"))
              (let-exp 'f
                       (proc-exp 'f
                                 (proc-exp 'x
                                           (let-exp 'f
                                                    (call-exp (var-exp 'f) (var-exp 'f))
                                                    (var-exp 'x))))
                       (let-exp 'f
                                (call-exp (var-exp 'f) (var-exp 'f))
                                (const-exp 5)))
              "[letrec] letrec f(x) = e1 in e2 se traduce a la autoaplicación")

(check-equal? (desugar (parse "letrec f(f) = f in 5"))
              (let-exp 'f (proc-exp 'f (var-exp 'f)) (const-exp 5))
              "[letrec-igual] si el parámetro se llama como la función, no hay recursión")

(check-equal? (desugar (parse "letrec f(x) = add(x, 1) in true"))
              (let-exp 'f
                       (proc-exp 'f
                                 (proc-exp 'x
                                           (let-exp 'f
                                                    (call-exp (var-exp 'f) (var-exp 'f))
                                                    (diff-exp (var-exp 'x)
                                                              (diff-exp (const-exp 0)
                                                                        (const-exp 1))))))
                       (let-exp 'f
                                (call-exp (var-exp 'f) (var-exp 'f))
                                (zero?-exp (const-exp 0))))
              "[letrec] el cuerpo y la expresión también se traducen")

;; programas

(check-equal? (run "letrec suma(n) = if zero?(n) then 0 else +(n, (suma -(n, 1)))
                    in (suma 6)")
              (intval 21)
              "suma recursiva: 6 + 5 + 4 + 3 + 2 + 1")

(check-equal? (run "letrec fib(n) = if less?(n, 2)
                                    then n
                                    else +((fib -(n, 1)), (fib -(n, 2)))
                    in +((fib 5), (fib 6))")
              (intval 13)
              "dos llamadas recursivas en el mismo cuerpo: 5 + 8")

(check-equal? (run "letrec largo(l) = if null?(l)
                                      then 0
                                      else +(1, (largo cdr(l)))
                    in (largo list(7, 8, 9))")
              (intval 3)
              "recursión sobre una lista")

(check-equal? (run "letrec suma(n) = if zero?(n) then 0 else +(n, (suma -(n, 1)))
                    in (suma 0)")
              (intval 0)
              "borde: el caso base, sin ninguna llamada recursiva")

;; los nombres

(check-equal? (run "let g = 10
                    in letrec suma(n) = if zero?(n) then g else +(n, (suma -(n, 1)))
                       in (suma 3)")
              (intval 16)
              "una g de afuera, usada dentro del cuerpo, sigue siendo la de afuera")

(check-equal? (run "let g = 10
                    in letrec suma(n) = if zero?(n) then 0 else +(n, (suma -(n, 1)))
                       in +((suma 3), g)")
              (intval 16)
              "una g de afuera, usada en el cuerpo del letrec, sigue siendo la de afuera")

(check-equal? (run "let f = 100
                    in letrec f(n) = if zero?(n) then 0 else +(n, (f -(n, 1)))
                       in (f 3)")
              (intval 6)
              "una f de afuera queda tapada por la f del letrec, en el cuerpo y en e2")

(check-equal? (run "letrec f(x) = x in (f 7)")
              (intval 7)
              "borde: un cuerpo que no se llama a sí mismo")

(check-equal? (run "letrec f(f) = f in (f 5)")
              (intval 5)
              "borde: el parámetro tapa a la función")

(check-equal? (run "letrec f(x) = if zero?(x) then 0 else (f -(x, 1))
                    in letrec g(y) = (f y)
                       in (g 4)")
              (intval 0)
              "un letrec dentro del cuerpo de otro")
