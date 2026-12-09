\ efficient-sort-tests.forth -- Suite de pruebas de Efficient Sort
\ Especificación: 08_Efficient_Sort
\
\ Representación (contrato 4b): una secuencia es una dirección alineada no nula;
\ su primera celda es la longitud y siguen los enteros con signo. La dirección 0
\ es la entrada ausente (`absent`), distinta de la secuencia vacía presente.
\ Los fixtures son datos de solo lectura: cada caso ordena una copia propia.
\
\ Los 11 casos de la tabla se expanden en 14 entradas (la fila de impar/par
\ aporta 2, «dos elementos» 3 y «un solo elemento y vacía» 2); la fila de
\ ausencia se prueba aparte. Cada entrada se ejecuta con los cuatro algoritmos.
\ Grupos: ordenamiento y propiedad, ausencia, heap, superficie de prueba, nodo
\ y árbol LLRB.
\ Nota: las dependencias se cargan desde run-tests.forth.

\ ============================================================
\ Fixtures: entradas (in-*) y salidas esperadas (out-*), con longitud
\ ============================================================

create in-unordered    6 , 12 , 11 , 13 , 5 , 6 , 7 ,
create out-unordered   6 , 5 , 6 , 7 , 11 , 12 , 13 ,
create in-duplicates   6 , 4 , 10 , 3 , 5 , 1 , 4 ,
create out-duplicates  6 , 1 , 3 , 4 , 4 , 5 , 10 ,
create in-all-equal    3 , 5 , 5 , 5 ,
create out-all-equal   3 , 5 , 5 , 5 ,
create in-ascending    5 , 1 , 2 , 3 , 4 , 5 ,
create out-ascending   5 , 1 , 2 , 3 , 4 , 5 ,
create in-reverse      6 , 9 , 8 , 7 , 6 , 5 , 4 ,
create out-reverse     6 , 4 , 5 , 6 , 7 , 8 , 9 ,
create in-odd          3 , 3 , 1 , 2 ,
create out-odd         3 , 1 , 2 , 3 ,
create in-even         4 , 4 , 2 , 1 , 3 ,
create out-even        4 , 1 , 2 , 3 , 4 ,
create in-negatives    5 , 0 , -5 , 7 , -2 , 3 ,
create out-negatives   5 , -5 , -2 , 0 , 3 , 7 ,
create in-two-desc     2 , 2 , 1 ,
create out-two-desc    2 , 1 , 2 ,
create in-two-asc      2 , 1 , 2 ,
create out-two-asc     2 , 1 , 2 ,
create in-two-equal    2 , 1 , 1 ,
create out-two-equal   2 , 1 , 1 ,
create in-rep-neg      3 , -1 , 0 , -1 ,
create out-rep-neg     3 , -1 , -1 , 0 ,
create in-single       1 , 1 ,
create out-single      1 , 1 ,
create in-empty        0 ,
create out-empty       0 ,
create in-zero         1 , 0 ,
create in-minus-one    1 , -1 ,

\ Referencias de árbol (Vía A: la suite inspecciona los nodos directamente)
create in-tree-12      2 , 1 , 2 ,
create in-tree-321     3 , 3 , 2 , 1 ,
create in-tree-312     3 , 3 , 1 , 2 ,
create in-tree-up      7 , 1 , 2 , 3 , 4 , 5 , 6 , 7 ,
create in-tree-down    7 , 7 , 6 , 5 , 4 , 3 , 2 , 1 ,
create in-tree-counts  5 , 2 , 2 , 1 , 3 , 2 ,

\ Tabla de casos: 4 celdas por entrada (salida, entrada, nombre, longitud)
: add-case ( out in c-addr u -- )
    2>r swap , , 2r> swap , ,
;

create case-table
    out-unordered  in-unordered  s" an unordered sequence"       add-case
    out-duplicates in-duplicates s" a sequence with duplicates"   add-case
    out-all-equal  in-all-equal  s" an all-equal sequence"        add-case
    out-ascending  in-ascending  s" an ascending sequence"        add-case
    out-reverse    in-reverse    s" a reverse-ordered sequence"   add-case
    out-odd        in-odd        s" an odd-sized sequence"        add-case
    out-even       in-even       s" an even-sized sequence"       add-case
    out-negatives  in-negatives  s" a sequence with negatives"    add-case
    out-two-desc   in-two-desc   s" two elements [2 1]"           add-case
    out-two-asc    in-two-asc    s" two elements [1 2]"           add-case
    out-two-equal  in-two-equal  s" two elements [1 1]"           add-case
    out-rep-neg    in-rep-neg    s" repeated negatives"           add-case
    out-single     in-single     s" a single element"             add-case
    out-empty      in-empty      s" an empty sequence"            add-case
14 constant case-total

: case-out  ( entry -- seq ) @ ;
: case-in   ( entry -- seq ) cell+ @ ;
: case-name ( entry -- c-addr u ) 2 cells + dup @ swap cell+ @ ;
: case-at   ( i -- entry ) 4 cells * case-table + ;

\ ============================================================
\ Utilidades
\ ============================================================

: assert-true ( flag -- ) -1 assert-equals ;

: seq= ( a b -- flag )
    { a b }
    a 0= b 0= or if 0 exit then
    a seq-len b seq-len <> if 0 exit then
    a seq-len 0 ?do
        a i seq-at @ b i seq-at @ <> if 0 unloop exit then
    loop
    -1
;

variable sort-xt
variable sort-mutable
variable name-a
variable name-u
variable cname-a
variable cname-u

: set-sort ( xt mutable c-addr u -- )
    name-u ! name-a ! sort-mutable ! sort-xt !
;

: set-case-name ( entry -- ) case-name cname-u ! cname-a ! ;

\ Etiqueta "<algoritmo> should <comportamiento> (<caso>)"
: label-for ( c-addr u -- )
    name-a @ name-u @ set-label
    s"  should " append-label
    append-label
    s"  for " append-label
    cname-a @ cname-u @ append-label
;

: label-sort ( c-addr u -- )
    name-a @ name-u @ set-label
    s"  should " append-label
    append-label
;

\ ============================================================
\ Grupo: ordenamiento y propiedad (cada caso x 4 algoritmos)
\ ============================================================

variable work
variable res

: run-sort-case ( entry -- )
    dup set-case-name
    dup case-in seq-copy work !
    work @ sort-xt @ execute res !
    s" return a present sequence" label-for
    res @ 0<> assert-true
    s" match the expected order, length and frequencies" label-for
    res @ over case-out seq= assert-true
    sort-mutable @ if
        s" keep the input identity" label-for
        res @ work @ = assert-true
    else
        s" return another container" label-for
        res @ work @ <> assert-true
        s" leave the input unchanged" label-for
        work @ over case-in seq= assert-true
        res @ free throw
    then
    drop
    work @ free throw
;

: run-sort-cases ( -- )
    case-total 0 ?do i case-at run-sort-case loop
;

: test-quick-sort ( -- )
    ['] quick-sort -1 s" quick-sort" set-sort run-sort-cases ;
: test-merge-sort ( -- )
    ['] merge-sort 0 s" merge-sort" set-sort run-sort-cases ;
: test-heap-sort ( -- )
    ['] heap-sort -1 s" heap-sort" set-sort run-sort-cases ;
: test-red-black-tree-sort ( -- )
    ['] red-black-tree-sort 0 s" red-black-tree-sort" set-sort run-sort-cases ;

\ ============================================================
\ Grupo: ausencia separada de [], [0] y [-1]
\ ============================================================

: check-present ( fixture c-addr u -- )
    { fx a u }
    fx seq-copy work !
    a u label-sort
    work @ sort-xt @ execute res !
    res @ 0<> assert-true
    a u label-sort
    s"  with the same content" append-label
    res @ fx seq= assert-true
    sort-mutable @ 0= if res @ free throw then
    work @ free throw
;

: run-absent ( -- )
    s" return absent for absent input" label-sort
    0 sort-xt @ execute 0 assert-equals
    in-empty  s" return a present empty sequence for []" check-present
    in-zero   s" return a present [0] for [0]" check-present
    in-minus-one s" return a present [-1] for [-1]" check-present
;

: test-quick-sort-absent
    ['] quick-sort -1 s" quick-sort" set-sort run-absent ;
: test-merge-sort-absent
    ['] merge-sort 0 s" merge-sort" set-sort run-absent ;
: test-heap-sort-absent
    ['] heap-sort -1 s" heap-sort" set-sort run-absent ;
: test-red-black-tree-sort-absent
    ['] red-black-tree-sort 0 s" red-black-tree-sort" set-sort run-absent ;

\ ============================================================
\ Grupo: heap (heap-build y sift-down como superficie de prueba)
\ ============================================================

\ Padre >= hijos en el prefijo de n elementos
: heap-ok? ( arr n -- flag )
    { arr n }
    -1
    n 0 ?do
        i 2* 1+ n < if arr i 2* 1+ elt arr i elt > if drop 0 then then
        i 2* 2 + n < if arr i 2* 2 + elt arr i elt > if drop 0 then then
    loop
;

\ Sufijo [n, len) ordenado y prefijo <= primer elemento del sufijo
: suffix-ok? ( arr n -- flag )
    { arr n }
    arr seq-len { len }
    -1
    len n 1+ > if
        len n 1+ ?do
            arr i elt arr i 1- elt < if drop 0 then
        loop
    then
    n 0> n len < and if
        n 0 ?do arr i elt arr n elt > if drop 0 then loop
    then
;

variable h-build
variable h-steps

: run-heap-case ( entry -- )
    s" heap-sort" name-u ! name-a !
    dup set-case-name
    case-in seq-copy { arr }
    arr seq-len { len }
    arr heap-build drop
    s" heap-build should build a max-heap" label-for
    arr len heap-ok? assert-true
    -1 h-steps !
    len 1 > if
        2 len do
            i 1- { j }
            arr 0 elt arr j elt arr 0 seq-at ! arr j seq-at !
            arr j 0 sift-down drop
            arr j heap-ok? h-steps @ and h-steps !
            arr j suffix-ok? h-steps @ and h-steps !
        -1 +loop
    then
    s" sift-down should keep heap, sorted suffix and prefix bound after every extraction" label-for
    h-steps @ assert-true
    arr free throw
;

: test-heap-steps ( -- )
    s" heap-sort" name-u ! name-a !
    case-total 0 ?do i case-at run-heap-case loop
;

\ ============================================================
\ Grupo: superficie de prueba (llamadas inválidas y bordes)
\ ============================================================

\ La especificación exige absent ante una llamada pública inválida, sin mutar.
: test-sift-down-bounds ( -- )
    in-unordered seq-copy work !
    s" sift-down" set-label
    s"  should return absent for absent input" append-label
    0 0 0 sift-down 0 assert-equals
    s" sift-down" set-label
    s"  should return absent when n is zero" append-label
    work @ 0 0 sift-down 0 assert-equals
    s" sift-down" set-label
    s"  should return absent when n exceeds the length" append-label
    work @ 7 0 sift-down 0 assert-equals
    s" sift-down" set-label
    s"  should return absent for a negative root" append-label
    work @ 3 -1 sift-down 0 assert-equals
    s" sift-down" set-label
    s"  should return absent when root is not less than n" append-label
    work @ 3 3 sift-down 0 assert-equals
    s" sift-down" set-label
    s"  should return absent when root is beyond the sequence" append-label
    work @ 3 6 sift-down 0 assert-equals
    s" sift-down" set-label
    s"  should leave the sequence unchanged after an invalid call" append-label
    work @ in-unordered seq= assert-true
    s" sift-down" set-label
    s"  should return the same sequence for a valid prefix" append-label
    work @ 3 0 sift-down work @ = assert-true
    work @ free throw
;

: test-heap-build-edges ( -- )
    s" heap-build" set-label
    s"  should return absent for absent input" append-label
    0 heap-build 0 assert-equals
    in-empty seq-copy work !
    s" heap-build" set-label
    s"  should return the same empty sequence" append-label
    work @ heap-build work @ = assert-true
    s" heap-build" set-label
    s"  should keep the empty length" append-label
    work @ seq-len 0 assert-equals
    work @ free throw
    in-single seq-copy work !
    s" heap-build" set-label
    s"  should return the same singleton sequence" append-label
    work @ heap-build work @ = assert-true
    s" heap-build" set-label
    s"  should keep the singleton length" append-label
    work @ seq-len 1 assert-equals
    work @ free throw
;

\ ============================================================
\ Grupo: nodo LLRB y árbol (celdas: key count color left right)
\ ============================================================

\ Un nodo ausente o inválido devuelve un valor imposible: no se accede a memoria nula
: n-cell ( node i -- x ) over 100000000 u< if 2drop 12345678 else cells + @ then ;
: n-key   ( node -- x ) 0 n-cell ;
: n-count ( node -- x ) 1 n-cell ;
: n-color ( node -- x ) 2 n-cell ;
: n-left  ( node -- x ) 3 n-cell ;
: n-right ( node -- x ) 4 n-cell ;

-1 constant red
0 constant black

variable a-bst
variable a-root
variable a-rr
variable a-bh
variable a-rightred
variable a-pos
variable count-sum

: reset-flags ( -- )
    -1 a-bst ! -1 a-root ! -1 a-rr ! -1 a-bh ! -1 a-rightred ! -1 a-pos !
;

\ Devuelve la altura negra del subárbol y registra violaciones en las banderas
: walk ( node lo hi -- bh )
    { n lo hi }
    n 0= if 1 exit then
    n n-key lo > n n-key hi < and 0= if 0 a-bst ! then
    n n-count dup 1 < if 0 a-pos ! then count-sum +!
    n n-right 0<> if n n-right n-color red = if 0 a-rightred ! then then
    n n-color red = if
        n n-left  0<> if n n-left  n-color red = if 0 a-rr ! then then
        n n-right 0<> if n n-right n-color red = if 0 a-rr ! then then
    then
    n n-left  lo n n-key recurse { lbh }
    n n-right n n-key hi recurse { rbh }
    lbh rbh <> if 0 a-bh ! then
    lbh n n-color black = if 1+ then
;

\ Revisa una inserción completa: acumula en las banderas y comprueba la suma
: check-tree ( root inserted -- )
    { root inserted }
    0 count-sum !
    root 0<> if root n-color black <> if 0 a-root ! then then
    root -1000000 1000000 walk drop
    count-sum @ inserted <> if 0 a-pos ! then
;

: label-tree ( c-addr u -- )
    s" llrb-insert" set-label
    s"  should " append-label
    append-label
    s"  for " append-label
    cname-a @ cname-u @ append-label
;

: insert-all ( seq -- root )
    { s }
    reset-flags
    0
    s seq-len 0 ?do
        s i elt llrb-insert
        dup i 1+ check-tree
    loop
;

: run-tree-case ( seq c-addr u -- )
    cname-u ! cname-a !
    insert-all { root }
    s" keep BST order against ancestor bounds" label-tree a-bst @ assert-true
    s" keep a black root" label-tree a-root @ assert-true
    s" avoid red-red links" label-tree a-rr @ assert-true
    s" keep equal black height" label-tree a-bh @ assert-true
    s" avoid red right links" label-tree a-rightred @ assert-true
    s" keep positive counts summing to the insertions" label-tree a-pos @ assert-true
    root rb-free
;

: test-llrb-insert-invariants ( -- )
    in-tree-12     s" [1 2]"             run-tree-case
    in-tree-321    s" [3 2 1]"           run-tree-case
    in-tree-312    s" [3 1 2]"           run-tree-case
    in-tree-up     s" [1 2 3 4 5 6 7]"   run-tree-case
    in-tree-down   s" [7 6 5 4 3 2 1]"   run-tree-case
    in-tree-counts s" [2 2 1 3 2]"       run-tree-case
;

: test-llrb-insert-shapes ( -- )
    s" [1 2]" cname-u ! cname-a !
    in-tree-12 insert-all { root }
    s" make 2 the root after a left rotation" label-tree
    root n-key 2 assert-equals
    s" leave 1 as red left child after a left rotation" label-tree
    root n-left n-key 1 assert-equals
    root n-left n-color red assert-equals
    s" leave no right child after a left rotation" label-tree
    root n-right 0 assert-equals
    root rb-free

    s" [3 2 1]" cname-u ! cname-a !
    in-tree-321 insert-all to root
    s" make 2 the root after a right rotation" label-tree
    root n-key 2 assert-equals
    root rb-free

    s" [3 1 2]" cname-u ! cname-a !
    in-tree-312 insert-all to root
    s" make 2 the root after combined rotations" label-tree
    root n-key 2 assert-equals
    root rb-free

    s" [2 2 1 3 2]" cname-u ! cname-a !
    in-tree-counts insert-all to root
    s" count key 2 three times" label-tree
    root n-key 2 assert-equals
    root n-count 3 assert-equals
    root rb-free
;

: test-rb-node-init ( -- )
    /rb-node allocate throw { node }
    node 7 rb-node-init
    s" rb-node-init" set-label
    s"  should store the key" append-label
    node n-key 7 assert-equals
    s" rb-node-init" set-label
    s"  should start with count 1" append-label
    node n-count 1 assert-equals
    s" rb-node-init" set-label
    s"  should start red" append-label
    node n-color red assert-equals
    s" rb-node-init" set-label
    s"  should start with NIL children" append-label
    node n-left 0 assert-equals
    node n-right 0 assert-equals
    node free throw
;
