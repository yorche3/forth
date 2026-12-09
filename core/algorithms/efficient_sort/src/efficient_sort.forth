\ efficient_sort.forth -- Modulo 08: ordenacion eficiente
\
\ Representacion: una secuencia es una direccion alineada y no nula; su primera
\ celda guarda la longitud y las siguientes, esa cantidad de enteros con signo.
\ La direccion 0 es la entrada ausente (`absent`), distinta de la secuencia vacia
\ presente, que conserva su celda de longitud. quick-sort y heap-sort ordenan
\ in-place sobre celdas mutables y devuelven la misma direccion; merge-sort y
\ red-black-tree-sort reservan una secuencia nueva (tambien para 0 y 1 elementos)
\ que libera el llamador con `free`.
\
\ Las palabras seq-len, seq-at, elt y seq-copy describen esa representacion y son
\ las que usa test/: no hay copia oculta ni acceso O(1) simulado sobre una lista
\ enlazada. Merge es top-down y estable (la izquierda gana los empates); por nivel
\ reserva un buffer local de la mitad izquierda, asi que usa O(n) memoria auxiliar
\ y O(n log n) asignacion acumulada. Heap opera sobre celdas con lecturas y
\ escrituras O(1): construir cuesta O(n), cada sift-down O(log n) y el orden
\ completo O(n log n) con O(1) memoria auxiliar. Quick usa Hoare con pivote en el
\ indice central, recurre solo sobre la particion menor e itera sobre la mayor,
\ de modo que la pila queda acotada por O(log n) aunque la particion se
\ desbalancee.
\
\ Forth no declara registros: un nodo LLRB ocupa cinco celdas, en orden key, count,
\ color, left y right. El hijo ausente es la direccion 0 (NIL); los colores son 0
\ para negro y -1 para rojo, y el color describe el enlace entrante. La insercion
\ repara el camino de vuelta y ennegrece la raiz devuelta, y la emision in-order
\ escribe en una salida preasignada de n + 1 celdas cuya primera celda es el
\ indice de escritura, de modo que cuesta O(n) y no concatena listas.
\
\ Superficie de prueba (Via A, no es API de dominio): heap-build, sift-down,
\ rb-node-init, llrb-insert, append-in-order y rb-free, mas las celdas del nodo.
\ Las invariantes las comprueba test/ leyendo esas celdas; src/ no expone un
\ is-valid opaco. sift-down exige 0 <= root < n <= longitud y devuelve absent ante
\ una llamada invalida, sin tocar la secuencia.

5 cells constant /rb-node
-1 constant rb-red
0 constant rb-black

\ ---------------------------------------------------------------------------
\ Representacion de secuencias
\ ---------------------------------------------------------------------------

: seq-len ( seq -- n ) @ ;
: seq-at  ( seq i -- addr ) 1+ cells + ;
: elt     ( seq i -- x ) seq-at @ ;

: seq-copy ( seq -- copy )
    { s }
    s seq-len 1+ cells allocate throw { c }
    s c s seq-len 1+ cells move
    c
;

\ ---------------------------------------------------------------------------
\ Quick sort: Hoare con pivote central
\ ---------------------------------------------------------------------------

: swap-elt ( arr i j -- )
    { arr i j }
    arr i elt
    arr j elt
    arr i seq-at !
    arr j seq-at !
;

\ Devuelve la frontera j con low <= j < high; el pivote es el valor del indice
\ central y no cambia durante la particion. Las guardas i < high y j > low evitan
\ leer fuera del rango.
: partition ( arr low high -- j )
    { arr low high }
    arr low high low - 2/ + elt { pivot }
    low { pi }
    high { pj }
    BEGIN
        BEGIN pi high < IF arr pi elt pivot < ELSE 0 THEN WHILE pi 1+ to pi REPEAT
        BEGIN pj low  > IF arr pj elt pivot > ELSE 0 THEN WHILE pj 1- to pj REPEAT
        pi pj <
    WHILE
        arr pi pj swap-elt
        pi 1+ to pi
        pj 1- to pj
    REPEAT
    pj
;

\ Recurre sobre la particion menor e itera sobre la mayor: la pila queda acotada
\ por O(log n) aunque la particion se desbalancee.
: quick-sort-impl ( arr low high -- )
    { arr low high }
    BEGIN low high < WHILE
        arr low high partition { p }
        p low - high p - <
        IF
            arr low p recurse
            p 1+ to low
        ELSE
            arr p 1+ high recurse
            p to high
        THEN
    REPEAT
;

: quick-sort ( arr -- result )
    dup 0= IF EXIT THEN
    dup seq-len { arr n }
    n 1 > IF arr 0 n 1- quick-sort-impl THEN
    arr
;

\ ---------------------------------------------------------------------------
\ Merge sort: top-down y estable, con buffer de la mitad izquierda
\ ---------------------------------------------------------------------------

\ Fusiona [lo, mid) y [mid, hi) escribiendo de izquierda a derecha: el destino
\ nunca alcanza la mitad derecha antes de haberla leido.
: merge-ranges ( arr lo mid hi -- )
    { arr lo mid hi }
    mid lo - { n1 }
    hi mid - { n2 }
    n1 cells allocate throw { buf }
    0 { ci }
    BEGIN ci n1 < WHILE
        arr lo ci + elt buf ci cells + !
        ci 1+ to ci
    REPEAT
    0 { li }
    0 { ri }
    lo { wi }
    BEGIN li n1 < ri n2 < AND WHILE
        buf li cells + @ arr mid ri + elt <=
        IF
            buf li cells + @ arr wi seq-at !
            li 1+ to li
        ELSE
            arr mid ri + elt arr wi seq-at !
            ri 1+ to ri
        THEN
        wi 1+ to wi
    REPEAT
    BEGIN li n1 < WHILE
        buf li cells + @ arr wi seq-at !
        li 1+ to li
        wi 1+ to wi
    REPEAT
    BEGIN ri n2 < WHILE
        arr mid ri + elt arr wi seq-at !
        ri 1+ to ri
        wi 1+ to wi
    REPEAT
    buf free throw
;

: merge-sort-impl ( arr lo hi -- )
    { arr lo hi }
    hi lo - 1 > IF
        lo hi + 2/ { mid }
        arr lo mid recurse
        arr mid hi recurse
        arr lo mid hi merge-ranges
    THEN
;

: merge-sort ( arr -- result )
    dup 0= IF EXIT THEN
    seq-copy { result }
    result seq-len { n }
    n 1 > IF result 0 n merge-sort-impl THEN
    result
;

\ ---------------------------------------------------------------------------
\ Heap sort: max-heap plano con sift-down iterativo
\ ---------------------------------------------------------------------------

\ Desciende mientras root no sea hoja. Precondicion interna: 0 <= root < n y
\ n <= longitud de arr.
: sift-down-impl ( arr n root -- )
    { arr n root }
    0 { largest }
    0 { left }
    BEGIN
        root n 2/ <
        IF
            root to largest
            root 2* 1+ to left
            arr left elt arr largest elt > IF left to largest THEN
            left n 1- <
            IF
                arr left 1+ elt arr largest elt > IF left 1+ to largest THEN
            THEN
            largest root <>
        ELSE
            0
        THEN
    WHILE
        arr root largest swap-elt
        largest to root
    REPEAT
;

\ Superficie de prueba: valida 0 <= root < n <= longitud antes de escribir y
\ devuelve absent si la entrada es ausente o la llamada es invalida.
: sift-down ( arr n root -- result )
    { arr n root }
    arr 0= IF
        0
    ELSE
        arr seq-len { len }
        n 0> n len <= AND root 0>= AND root n < AND
        IF
            arr n root sift-down-impl
            arr
        ELSE
            0
        THEN
    THEN
;

\ Construye un max-heap bottom-up sobre la misma secuencia: cuesta O(n).
: heap-build ( arr -- result )
    { arr }
    arr 0= IF
        0
    ELSE
        arr seq-len { n }
        n 2/ 1- { i }
        BEGIN i 0>= WHILE
            arr n i sift-down-impl
            i 1- to i
        REPEAT
        arr
    THEN
;

: heap-sort ( arr -- result )
    { arr }
    arr 0= IF
        0
    ELSE
        arr seq-len { n }
        n 1 > IF
            arr heap-build drop
            n 1- { i }
            BEGIN i 0> WHILE
                arr 0 i swap-elt
                arr i 0 sift-down-impl
                i 1- to i
            REPEAT
        THEN
        arr
    THEN
;

\ ---------------------------------------------------------------------------
\ Arbol rojo-negro LLRB 2-3: nodo propio de cinco celdas
\ ---------------------------------------------------------------------------

: rb-key    ( node -- x ) @ ;
: rb-count  ( node -- x ) cell+ @ ;
: rb-color  ( node -- x ) 2 cells + @ ;
: rb-left   ( node -- x ) 3 cells + @ ;
: rb-right  ( node -- x ) 4 cells + @ ;

: rb-key!   ( x node -- ) ! ;
: rb-count! ( x node -- ) cell+ ! ;
: rb-color! ( x node -- ) 2 cells + ! ;
: rb-left!  ( x node -- ) 3 cells + ! ;
: rb-right! ( x node -- ) 4 cells + ! ;

: rb-node-init ( node value -- )
    { node value }
    value node rb-key!
    1 node rb-count!
    rb-red node rb-color!
    0 node rb-left!
    0 node rb-right!
;

: rb-node-new ( value -- node )
    { value }
    /rb-node allocate throw { node }
    node value rb-node-init
    node
;

: rb-red? ( node -- flag )
    dup IF rb-color rb-red = ELSE drop 0 THEN
;

: rb-opposite ( color -- color ) -1 swap - ;

\ Las rotaciones transfieren el color del enlace: el hijo hereda el color del
\ nodo y el nodo pasa a rojo, de modo que count viaja con su clave.
: rb-rotate-left ( node -- newroot )
    { node }
    node rb-right { child }
    child rb-left node rb-right!
    node child rb-left!
    node rb-color child rb-color!
    rb-red node rb-color!
    child
;

: rb-rotate-right ( node -- newroot )
    { node }
    node rb-left { child }
    child rb-right node rb-left!
    node child rb-right!
    node rb-color child rb-color!
    rb-red node rb-color!
    child
;

\ Precondicion: ambos hijos presentes y rojos, garantizada por la insercion.
: rb-flip-colors ( node -- )
    { node }
    node rb-color rb-opposite node rb-color!
    node rb-left rb-color rb-opposite node rb-left rb-color!
    node rb-right rb-color rb-opposite node rb-right rb-color!
;

: right-red-not-left-red? ( node -- flag )
    dup rb-right rb-red?
    IF rb-left rb-red? 0= ELSE drop 0 THEN
;

: left-left-red? ( node -- flag )
    dup rb-left rb-red?
    IF rb-left rb-left rb-red? ELSE drop 0 THEN
;

: both-red? ( node -- flag )
    dup rb-left rb-red?
    IF rb-right rb-red? ELSE drop 0 THEN
;

: rb-rotate-left-if-needed ( node -- node )
    dup right-red-not-left-red? IF rb-rotate-left ELSE THEN
;

: rb-rotate-right-if-needed ( node -- node )
    dup left-left-red? IF rb-rotate-right ELSE THEN
;

: rb-flip-if-needed ( node -- node )
    dup both-red? IF dup rb-flip-colors ELSE THEN
;

\ Las tres reglas se aplican en orden, porque una rotacion puede exponer la
\ siguiente; cada una inspecciona el nodo que devolvio la anterior. Un duplicado
\ solo incrementa el contador del nodo.
: rb-insert-node ( node value -- node )
    { node value }
    node 0= IF
        value rb-node-new
    ELSE
        value node rb-key <
        IF
            node rb-left value recurse node rb-left!
        ELSE
            value node rb-key >
            IF
                node rb-right value recurse node rb-right!
            ELSE
                node rb-count 1+ node rb-count!
            THEN
        THEN
        node rb-rotate-left-if-needed
        rb-rotate-right-if-needed
        rb-flip-if-needed
    THEN
;

\ Insercion completa: repara el camino y pinta la raiz de negro.
: rb-blacken ( node -- node )
    dup rb-black swap rb-color!
;

: llrb-insert ( node value -- node )
    rb-insert-node dup IF rb-blacken THEN
;

\ Emite las claves in-order. La primera celda de result es el indice de escritura,
\ asi que la salida queda con su longitud en esa celda.
: append-in-order ( node result -- )
    { node result }
    node 0<> IF
        node rb-left result recurse
        node rb-count { c }
        BEGIN c 0> WHILE
            node rb-key result @ 1+ cells result + !
            result @ 1+ result !
            c 1- to c
        REPEAT
        node rb-right result recurse
    THEN
;

: rb-free ( node -- )
    { node }
    node 0<> IF
        node rb-left recurse
        node rb-right recurse
        node free throw
    THEN
;

: red-black-tree-sort ( arr -- result )
    { arr }
    arr 0= IF
        0
    ELSE
        arr seq-len { n }
        n 1+ cells allocate throw { result }
        0 result !
        0 { root }
        0 { i }
        BEGIN i n < WHILE
            root arr i elt llrb-insert to root
            i 1+ to i
        REPEAT
        root result append-in-order
        root rb-free
        result
    THEN
;
