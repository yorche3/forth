include ../src/efficient_sort.forth
include test.forth
include efficient-sort-tests.forth

: run-all-tests ( -- )
    init-tests

    test-quick-sort
    test-merge-sort
    test-heap-sort
    test-red-black-tree-sort

    test-quick-sort-absent
    test-merge-sort-absent
    test-heap-sort-absent
    test-red-black-tree-sort-absent

    test-heap-steps
    test-sift-down-bounds
    test-heap-build-edges

    test-rb-node-init
    test-llrb-insert-invariants
    test-llrb-insert-shapes

    test-report
;

run-all-tests
bye
