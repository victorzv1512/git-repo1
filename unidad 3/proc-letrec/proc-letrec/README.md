# proc-letrec

Ejercicios 1 de la unidad 3: `letrec` como azúcar sintáctica sobre `proc-02-procedimientos`.
`value-of` nunca ve un `letrec`: `desugar.rkt` lo traduce a autoaplicación.

Regla de transformación:

    letrec f(x) = e1 in e2  ⇝  let f = proc (f) proc (x) let f = (f f) in e1
                               in let f = (f f) in e2

y, si el parámetro se llama igual que la función (no hay recursión posible):

    letrec f(f) = e1 in e2  ⇝  let f = proc (f) e1 in e2

Archivos que se modifican: `lexer.rkt`, `parser.rkt`, `ast.rkt` y `desugar.rkt`.
No se tocan `env.rkt` ni `interp.rkt`, que la ruta 2 sí necesita.

Se agregan las pruebas de `tests/letrec-tests.rkt`. Las pruebas de procedimientos de
varios parámetros no están, porque no son de esta versión.

Comandos, desde esta carpeta: `make test`, `make run`
(en Windows: `raco test --make tests` y `racket -y main.rkt`).
