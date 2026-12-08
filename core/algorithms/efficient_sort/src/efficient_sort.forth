\ efficient_sort.forth -- Contract and operation stubs
\
\ A sequence is an aligned, nonzero address: its first cell holds the length
\ and the following cells hold that many signed integers. A present empty
\ sequence still has its own length cell. Address 0 denotes absent.
\ Quick and heap return the input address; merge and tree sort return a new
\ allocation owned by the caller, including for empty and singleton inputs.
\ The caller releases allocated sequences with Forth's free.
\
\ Forth has no record declarations: an LLRB node occupies five cells, in order
\ key, count, color, left and right. Child address 0 is NIL; colors are 0 for
\ black and -1 for red. Tests can inspect these cells directly.

5 cells constant /rb-node

\ Domain operations

: quick-sort ( arr -- result )
    drop 0
;

: merge-sort ( arr -- result )
    drop 0
;

: heap-sort ( arr -- result )
    drop 0
;

: red-black-tree-sort ( arr -- result )
    drop 0
;

\ Internal test surface: the words and node cells are visible to test/.
\ sift-down requires 0 <= root < n <= the sequence length.

: heap-build ( arr -- result )
    drop 0
;

: sift-down ( arr n root -- result )
    2drop drop 0
;

: rb-node-init ( node value -- )
    2drop
;

: llrb-insert ( node value -- node )
    2drop 0
;

\ result has room for all emitted values; its length is the next write index.
: append-in-order ( node result -- )
    2drop
;

: rb-free ( node -- )
    drop
;
