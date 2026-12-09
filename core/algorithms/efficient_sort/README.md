# Efficient Sort — Forth

Implementación de la especificación [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **Forth** (Gforth 0.7.3), con un único archivo fuente y el runner de pruebas casero del repositorio.

Implementation of the [08_Efficient_Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) specification in **Forth** (Gforth 0.7.3), with a single source file and the repository's custom test runner.

**ES:** Los cuatro ordenamientos —Quick Sort, Merge Sort, Heap Sort y árbol rojo-negro LLRB— se implementan a mano, incluidas las comparaciones y los nodos del árbol. Una secuencia es una dirección a la primera de `n + 1` celdas: la celda 0 guarda la longitud y las siguientes, los enteros con signo. La dirección `0` es la entrada ausente, distinta de la secuencia vacía presente.

**EN:** All four sorts —Quick Sort, Merge Sort, Heap Sort and an LLRB red-black tree— are implemented by hand, comparisons and tree nodes included. A sequence is the address of the first of `n + 1` cells: cell 0 holds the length and the following cells hold the signed integers. Address `0` is absent input, distinct from a present empty sequence.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / File | Propósito / Purpose |
|---|---|
| [`src/efficient_sort.forth`](src/efficient_sort.forth) | Las cuatro operaciones del contrato, las palabras de representación (`seq-len`, `seq-at`, `elt`, `seq-copy`) y la superficie de prueba de la Vía A / The contract's four operations, the representation words (`seq-len`, `seq-at`, `elt`, `seq-copy`) and the Path A test surface |
| [`test/test.forth`](test/test.forth) | Framework de testing unitario: `init-tests`, `set-label`, `append-label`, `assert-equals`, `test-report` / Minimal unit-test framework |
| [`test/efficient-sort-tests.forth`](test/efficient-sort-tests.forth) | Suite: ordenamiento y propiedad, ausencia, heap, superficie de prueba y árbol LLRB / Suite: sorting and ownership, absence, heap, test surface and LLRB tree |
| [`test/run-tests.forth`](test/run-tests.forth) | Punto de entrada: carga el módulo y el framework, y ejecuta todos los grupos / Entry point: loads the module and the framework, and runs every group |

**Estructura de directorios / Directory structure:**

```text
efficient_sort/
├── src/
│   └── efficient_sort.forth        # Los cuatro algoritmos y el árbol LLRB
├── test/
│   ├── test.forth                  # Framework de testing unitario
│   ├── efficient-sort-tests.forth  # 14 entradas × 4 algoritmos + ausencia + heap + árbol
│   └── run-tests.forth             # Punto de entrada
└── README.md
```

**Desviación respecto a la ubicación esperada / Deviation from expected location:**

**ES:** La especificación propone `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y `test/run_tests.ext`. Aquí se usa la extensión `.forth` y el *naming* `kebab-case` de las palabras, que es la convención del lenguaje y la que ya siguen `core/algorithms/data_structures_basics/` y `core/foundations/numbers/`. El punto de entrada **sí** existe (`test/run-tests.forth`) y se añade `test/test.forth` con el framework, igual que en esos módulos.

**EN:** The specification suggests `src/efficient_sort.ext`, `test/efficient_sort_test.ext` and `test/run_tests.ext`. This module uses the `.forth` extension and the language's `kebab-case` word naming, the convention already followed by `core/algorithms/data_structures_basics/` and `core/foundations/numbers/`. The entry point **does** exist (`test/run-tests.forth`) and `test/test.forth` is added with the framework, as in those modules.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto se creó a mano, sin herramientas de *scaffolding*. Forth no tiene gestor de paquetes ni framework de pruebas estándar, así que se reutiliza el esquema del repositorio: un runner casero (`test/test.forth`), un archivo de suites y un punto de entrada.

No hay tipos contenedores en Forth: la secuencia se declara por convenio sobre un bloque plano de celdas. `seq-copy` reserva `n + 1` celdas con `allocate throw` y las copia con `move`; merge y rojo-negro reservan su salida y el llamador la libera con `free throw`. Quick y heap escriben sobre las celdas recibidas y devuelven la misma dirección.

**EN:** The project was created by hand, without scaffolding tools. Forth has no package manager or standard test framework, so the repository's scheme is reused: a custom runner (`test/test.forth`), a suites file and an entry point.

Forth has no container types: the sequence is declared by convention over a flat block of cells. `seq-copy` reserves `n + 1` cells with `allocate throw` and copies them with `move`; merge and red-black reserve their output and the caller frees it with `free throw`. Quick and heap write over the received cells and return the same address.

```bash
mkdir -p src test
```

---

## 📄 Configuración clave / Key Configuration

**ES:** No aplica: Forth se interpreta directamente con `gforth` y no hay manifiesto, fichero de construcción ni dependencias. La única configuración es la del propio fuente: el reparto de celdas de la secuencia, la constante de tamaño del nodo y los colores. El contrato completo son las palabras siguientes, con su efecto en la pila.

**EN:** Not applicable: Forth is interpreted directly with `gforth` and there is no manifest, build file or dependencies. The only configuration is the source's own: the sequence's cell layout, the node size constant and the colours. The full contract is the following words, with their stack effect.

```forth
\ Secuencia / Sequence
seq-len  ( seq -- n )
seq-at   ( seq i -- addr )
elt      ( seq i -- x )
seq-copy ( seq -- copy )

\ Contrato / Contract
quick-sort           ( arr -- result )
merge-sort           ( arr -- result )
heap-sort            ( arr -- result )
red-black-tree-sort  ( arr -- result )

\ Superficie de prueba (Vía A) / Test surface (Path A)
heap-build     ( arr -- result )
sift-down      ( arr n root -- result )
rb-node-init   ( node value -- )
llrb-insert    ( node value -- node )
append-in-order ( node result -- )
rb-free        ( node -- )
```

**ES:** El reparto de campos es fijo y lo fijan las palabras de acceso: secuencia `celda 0 = longitud`, `celda i + 1 = elemento i`; nodo LLRB `celda 0 = clave`, `celda 1 = contador`, `celda 2 = color`, `celda 3 = hijo izquierdo`, `celda 4 = hijo derecho`. La constante `/rb-node` vale `5 cells`, `rb-red` vale `-1` y `rb-black` vale `0`.

**EN:** The field layout is fixed and pinned down by the accessor words: sequence `cell 0 = length`, `cell i + 1 = element i`; LLRB node `cell 0 = key`, `cell 1 = count`, `cell 2 = colour`, `cell 3 = left child`, `cell 4 = right child`. The constant `/rb-node` is `5 cells`, `rb-red` is `-1` and `rb-black` is `0`.

---

## 🚀 Compilación y ejecución / Build & Run

Forth es interpretado; no hay compilación separada.

### Cargar el módulo / Load the module

```bash
gforth -e "include src/efficient_sort.forth bye"
```

**Salida real / Actual output:** sin salida, código de salida `0` (el módulo carga sin errores ni avisos).

### Ejecutar pruebas unitarias / Run unit tests

```bash
bash ../../../../scripts/data/forth_test.sh
```

**Salida real / Actual output:**

```text
tests runned 314
passed 314
failed 0
```

> **Nota:** el runner imprime un espacio final tras cada número. Se ha recortado aquí para no dejar espacios colgando en el Markdown.
>
> **Note:** the runner prints a trailing space after every number. It has been trimmed here so no trailing whitespace is left in the Markdown.

El runner `test/run-tests.forth` también se puede invocar directamente desde `test/` con `gforth run-tests.forth`; el *script* del repositorio es el que valida el formato del resumen y propaga el fallo al proceso. Acta de evidencia: [`docs/evidence/algorithms/efficient_sort/forth.md`](../../../../docs/evidence/algorithms/efficient_sort/forth.md).

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick-sort` | `arr → result` | `O(n log n)` promedio, `O(n²)` peor / average, worst | In-place: devuelve la misma dirección; `O(log n)` de pila / In-place: returns the same address; `O(log n)` stack |
| `merge-sort` | `arr → result` | `O(n log n)` en todos los casos / in all cases | Nueva secuencia estable; `O(n)` auxiliar por nivel / New stable sequence; `O(n)` auxiliary per level |
| `heap-sort` | `arr → result` | `O(n log n)` peor / worst | Max-heap plano, `sift-down` iterativo; in-place con `O(1)` auxiliar / Flat max-heap, iterative `sift-down`; in-place with `O(1)` auxiliary |
| `red-black-tree-sort` | `arr → result` | `O(n log n)` peor / worst | LLRB con contador; `O(d)` nodos y `O(n)` de salida / Counted LLRB; `O(d)` nodes and `O(n)` output |

### 🔀 Quick Sort: separar antes de ordenar / Separate before sorting

**ES:** La idea es que el pivote no necesita «saber» la posición de cada valor: basta con separar los menores a un lado y los mayores al otro y resolver cada mitad por separado. Esta implementación usa el esquema de **Hoare** con el elemento del **índice central** como pivote, cuyo valor no cambia durante una partición y se elige de nuevo en cada subproblema.

Los pasos son: elegir el pivote, avanzar un índice mientras los valores sean menores, retroceder el otro mientras sean mayores, intercambiar cuando ambos se detienen —incluso en igualdad, para que los duplicados no detengan el recorrido— y repetir hasta que los índices se crucen. La **invariante** es que todo lo que queda a la izquierda del índice `i` es `<= pivote` y todo lo que queda a la derecha de `j` es `>= pivote`; al cruzarse, `j` es la última posición de la partición izquierda y `low <= j < high`. Termina porque cada vuelta consume al menos un índice, y la partición es estrictamente menor que el rango, así que no hay recursión infinita. El coste es `O(n log n)` promedio y `O(n²)` peor, con `O(log n)` de pila porque solo se recurre sobre la partición menor y se itera sobre la mayor.

**Ejemplo razonado / Worked example:** con `[2 3 1]`, el pivote es el valor central `3`; el recorrido intercambia `3` con `1` y la frontera queda en `[2 1 | 3]`. La mitad `[2 1]` tiene pivote `2` y queda `[1 | 2]`. Resultado `[1 2 3]`, que es la salida real del comando de demostración de esta sección.

**EN:** The idea is that the pivot does not need to "know" where each value belongs: separating the smaller values on one side and the larger on the other, then solving each half, is enough. This implementation uses **Hoare**'s scheme with the **middle index** element as pivot, whose value does not change during a partition and is chosen anew for each subproblem.

The steps are: pick the pivot, advance one index while the values are smaller, move the other back while they are larger, exchange when both stop — including on equality, so duplicates do not stall the scan — and repeat until the indices cross. The **invariant** is that everything left of index `i` is `<= pivot` and everything right of `j` is `>= pivot`; when they cross, `j` is the last position of the left partition and `low <= j < high`. It terminates because every round consumes at least one index, and the partition is strictly smaller than the range, so no infinite recursion. Cost is `O(n log n)` average and `O(n²)` worst, with `O(log n)` stack because only the smaller partition recurses and the larger one is iterated.

**Worked example:** with `[2 3 1]` the pivot is the middle value `3`; the scan exchanges `3` with `1` and the boundary becomes `[2 1 | 3]`. The half `[2 1]` has pivot `2` and becomes `[1 | 2]`. Result `[1 2 3]`, which is the real output of the demonstration command in this section.

### 🧵 Merge Sort: ordenar antes de unir / Sort before joining

**ES:** Aquí el trabajo se divide: dos mitades ordenadas se combinan en una sola secuencia ordenada con un recorrido lineal. Los pasos son dividir recursivamente por la mitad, ordenar cada mitad y fusionarlas comparando los frentes y copiando el menor. La **invariante** de la fusión es que la salida ya escrita es la mezcla ordenada de los prefijos consumidos de ambas mitades, y el prefijo restante siempre es mayor o igual que el último emitido. Termina porque cada mitad es estrictamente menor y la fusión consume un elemento por vuelta. El coste es `O(n log n)` en todos los casos, con `O(n)` de memoria auxiliar: cada nivel reserva el buffer de la mitad izquierda y lo libera al terminar. Es **estable** porque en el empate gana la izquierda (`<=`).

**Ejemplo razonado / Worked example:** con `[4 1 3 2]` se divide en `[4 1]` y `[3 2]`, que se ordenan en `[1 4]` y `[2 3]`; la fusión compara `1` con `2`, luego `4` con `2`, `4` con `3` y emite `[1 2 3 4]`.

**EN:** Here the work is divided: two sorted halves are combined into one sorted sequence with a linear pass. The steps are to halve recursively, sort each half and merge them by comparing the fronts and copying the smaller one. The merge **invariant** is that the output written so far is the ordered mix of the consumed prefixes of both halves, and the remaining prefix is always greater than or equal to the last emitted value. It terminates because each half is strictly smaller and the merge consumes one element per round. Cost is `O(n log n)` in every case, with `O(n)` auxiliary memory: each level reserves the left half's buffer and frees it when done. It is **stable** because ties go to the left (`<=`).

**Worked example:** with `[4 1 3 2]` the halves are `[4 1]` and `[3 2]`, sorted into `[1 4]` and `[2 3]`; the merge compares `1` with `2`, then `4` with `2`, `4` with `3`, and emits `[1 2 3 4]`.

### 🏔️ Heap Sort: conservar solo el orden necesario / Retain only the needed order

**ES:** Un montículo no ordena todo: solo garantiza que cada padre es mayor o igual que sus hijos, lo justo para saber cuál es el máximo sin ordenar el resto. Esta implementación usa un **max-heap plano** sobre las mismas celdas de la secuencia, de modo que el acceso a un hijo es `2i + 1` y `2i + 2` con coste `O(1)`.

Los pasos son: construir el heap de abajo arriba llamando a `sift-down` desde `n/2 - 1` hasta `0` —cuesta `O(n)` porque la mayoría de los nodos son hojas—, intercambiar la raíz con el último elemento del prefijo pendiente y hundir la nueva raíz en ese prefijo. La **invariante** es doble: el prefijo `[0, n)` cumple padre `>=` hijos y el sufijo `[n, len)` está ordenado con todos sus valores `>=` los del prefijo. Termina porque cada extracción reduce el prefijo en uno. `sift-down` es iterativo, así que no consume pila, y el total es `O(n log n)` con `O(1)` de memoria auxiliar. No es estable.

**Ejemplo razonado / Worked example:** con `[2 1 3]`, `heap-build` deja `[3 1 2]` (la raíz `3` es mayor que sus dos hijos); la extracción intercambia `3` con el último y hunde el prefijo, quedando `[2 1 | 3]` y luego `[1 | 2 3]`. Resultado `[1 2 3]`.

**EN:** A heap does not sort everything: it only guarantees that each parent is greater than or equal to its children, just enough to know the maximum without ordering the rest. This implementation uses a **flat max-heap** over the sequence's own cells, so reaching a child is `2i + 1` and `2i + 2` at `O(1)` cost.

The steps are: build the heap bottom-up by calling `sift-down` from `n/2 - 1` down to `0` — `O(n)`, because most nodes are leaves —, exchange the root with the last element of the pending prefix, and sink the new root inside that prefix. The **invariant** is twofold: prefix `[0, n)` satisfies parent `>=` children and suffix `[n, len)` is sorted with every value `>=` the prefix's. It terminates because each extraction shrinks the prefix by one. `sift-down` is iterative, so it uses no stack, and the total is `O(n log n)` with `O(1)` auxiliary memory. It is not stable.

**Worked example:** with `[2 1 3]`, `heap-build` leaves `[3 1 2]` (root `3` is greater than both children); the extraction exchanges `3` with the last element and sinks the prefix, giving `[2 1 | 3]` and then `[1 | 2 3]`. Result `[1 2 3]`.

### 🌳 Rojo-negro y LLRB: ordenar enlaces sin formar una cadena / Order links without forming a chain

**ES:** Insertar en un árbol de búsqueda sin más produce una cadena cuando la entrada ya viene ordenada, y entonces buscar el siguiente elemento cuesta `O(n)`. El árbol rojo-negro evita esa degradación marcando cada enlace con un color y reparando el camino de vuelta tras insertar. Esta implementación usa **LLRB 2-3**, la variante que representa los nodos 3 de un árbol 2-3 como un enlace rojo inclinado a la izquierda.

Los pasos de `rb-insert-node` son: bajar por comparación de claves hasta un enlace ausente, crear el nodo —rojo, contador `1`— y, al volver, aplicar en orden las tres reglas: rotación izquierda si el enlace derecho es rojo y el izquierdo no, rotación derecha si hay dos enlaces rojos seguidos a la izquierda, y cambio de color si ambos hijos son rojos. `llrb-insert` ennegrece la raíz devuelta. Un valor repetido no crea nodo: incrementa el contador. Las **invariantes** son: orden ABB en todo el subárbol, raíz negra, ningún nodo rojo con hijo rojo, igual altura negra en todos los caminos y ningún enlace rojo derecho. Termina porque la recursión baja por una clave y sube una vez por nivel. Con `d` claves distintas y `n` valores hay `O(d)` nodos, cada inserción cuesta `O(log(d + 1))` y la emisión in-order `O(n)`.

La emisión no concatena listas: `append-in-order` escribe en una salida preasignada de `n + 1` celdas cuya primera celda es el índice de escritura, así que el recorrido completo cuesta `O(n)`.

**Ejemplo razonado / Worked example:** insertar `1` deja la raíz `1` negra. Insertar `2` crea un enlace rojo derecho y la rotación izquierda lo repara: la raíz pasa a ser `2` negra con `1` como hijo izquierdo rojo. Insertar `3` deja la raíz `2` negra con dos hijos negros `1` y `3`. Insertar `2, 1, 3, 2` deja la raíz `2` con contador `2` y dos hijos negros `1` y `3`; el recorrido in-order emite `1 2 2 3`, conservando la multiplicidad.

**EN:** Inserting into a plain search tree produces a chain when the input already arrives sorted, and then finding the next element costs `O(n)`. The red-black tree avoids that degradation by tagging each link with a colour and repairing the path back after insertion. This implementation uses **LLRB 2-3**, the variant that represents a 2-3 tree's 3-nodes as a red link leaning left.

The steps of `rb-insert-node` are: descend by key comparison to an absent link, create the node — red, count `1` — and, on the way back, apply the three rules in order: left rotation when the right link is red and the left is not, right rotation when two red links run left, and colour flip when both children are red. `llrb-insert` blackens the returned root. A repeated value creates no node: it increments the count. The **invariants** are: BST order over the whole subtree, black root, no red node with a red child, equal black height on every path and no red right link. It terminates because the recursion descends by one key and returns once per level. With `d` distinct keys and `n` values there are `O(d)` nodes, each insertion costs `O(log(d + 1))` and in-order emission `O(n)`.

Emission does not concatenate lists: `append-in-order` writes into a preallocated `n + 1` cell output whose first cell is the write index, so the whole traversal costs `O(n)`.

**Worked example:** inserting `1` leaves root `1` black. Inserting `2` creates a red right link and the left rotation repairs it: the root becomes `2` black with `1` as a red left child. Inserting `3` leaves root `2` black with two black children `1` and `3`. Inserting `2, 1, 3, 2` leaves root `2` with count `2` and two black children `1` and `3`; the in-order traversal emits `1 2 2 3`, preserving multiplicity.

**Salida real de los ejemplos / Actual output of the examples:**

```text
quick-sort [2 3 1] -> 1 2 3
merge-sort [4 1 3 2] -> 1 2 3 4
heap-build [2 1 3] -> 3 1 2
heap-sort [2 1 3] -> 1 2 3
quick-sort absent -> absent
```

```text
insert 1,2 -> (2 c1 /B L(1 c1 /R LNIL RNIL) RNIL)
insert 1,2,3 -> (2 c1 /B L(1 c1 /B LNIL RNIL) R(3 c1 /B LNIL RNIL))
insert 2,1,3,2 -> (2 c2 /B L(1 c1 /B LNIL RNIL) R(3 c1 /B LNIL RNIL))
rb sort [2,1,3,2] -> 1 2 2 3
```

**ES:** `.` imprime un espacio final tras cada número; se ha recortado en los bloques anteriores por la misma razón que en la salida de las pruebas. El árbol se muestra como `(clave c<contador> /<color> L<izquierdo> R<derecho>)`, con `NIL` para la dirección nula.

**EN:** `.` prints a trailing space after every number; it has been trimmed in the blocks above for the same reason as in the test output. The tree is shown as `(key c<count> /<colour> L<left> R<right>)`, with `NIL` for the null address.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Secuencia como dirección a celdas con longitud en la celda 0 / Sequence as an address to cells with the length in cell 0 | Lista enlazada, o pasar la longitud como argumento aparte / A linked list, or passing the length as a separate argument | Da acceso e intercambio `O(1)`, que es lo que exigen el heap plano y la partición in-place; con la longitud dentro del bloque, una sola dirección describe la secuencia y la suite puede comparar identidades / It gives `O(1)` access and exchange, which the flat heap and in-place partition need; with the length inside the block, one address describes the sequence and the suite can compare identities. |
| `absent` como dirección nula `0` / `absent` as null address `0` | Un centinela como `-1` o un par bandera/valor / A sentinel such as `-1`, or a flag/value pair | `0` no es una dirección válida, así que no colisiona con ninguna secuencia presente; `-1` y `0` sí son valores del dominio y confundirían un resultado válido con un fallo / `0` is not a valid address, so it cannot collide with any present sequence; `-1` and `0` are domain values and would confuse a valid result with a failure. |
| Merge y rojo-negro devuelven otra secuencia / Merge and red-black return another sequence | Ordenar in-place y devolver la misma dirección / Sorting in-place and returning the same address | El contrato exige preservar la entrada en esos dos algoritmos; una copia basta porque los elementos son enteros, no objetos que deban clonarse / The contract requires preserving the input for those two algorithms; a copy is enough because elements are integers, not objects to clone. |
| LLRB 2-3 con contador por clave / Counted LLRB 2-3 | Rojo-negro convencional u Okasaki / Conventional red-black or Okasaki | Es la variante de referencia de la especificación y su invariante de «ningún enlace rojo derecho» es comprobable directamente sobre las celdas / It is the specification's reference variant and its "no red right link" invariant is directly checkable on the cells. |
| Heap plano con `sift-down` iterativo / Flat heap with iterative `sift-down` | Árbol de nodos enlazados con punteros a hijos / A linked node tree with child pointers | El acceso por índice evita punteros y deja el auxiliar en `O(1)`; el hundimiento iterativo no consume pila / Index access avoids pointers and leaves auxiliary memory at `O(1)`; iterative sinking uses no stack. |
| Hoare con pivote central, recurrir sobre la partición menor / Hoare with middle pivot, recurse on the smaller partition | Lomuto, o recursión sobre ambas particiones / Lomuto, or recursing on both partitions | Mantiene la pila en `O(log n)` aunque la partición se desbalancee; el pivote central no cambia durante la partición / It keeps the stack at `O(log n)` even when the partition is unbalanced; the middle pivot does not change during the partition. |
| Merge top-down con buffer de la mitad izquierda / Top-down merge with a left-half buffer | Merge bottom-up, o copiar la secuencia completa / Bottom-up merge, or copying the whole sequence | Es la variante de referencia y basta medio buffer por nivel; la copia completa duplicaría la memoria auxiliar / It is the reference variant and half a buffer per level suffices; a full copy would double the auxiliary memory. |
| Una sola suite con grupos lógicos / A single suite with logical groups | Varios archivos de prueba separados / Several separate test files | El runner ejecuta todos los grupos desde un punto de entrada y propaga el fallo; la separación es lógica, no física / The runner executes every group from one entry point and propagates failure; separation is logical, not physical. |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| Secuencia mutable con acceso `O(1)` / Mutable sequence with `O(1)` access | Dirección a `n + 1` celdas con la longitud en la celda 0 / Address to `n + 1` cells with the length in cell 0 | Forth no tiene tipos contenedores: la forma se documenta y las palabras `seq-len`, `seq-at` y `elt` la fijan / Forth has no container types: the shape is documented and the `seq-len`, `seq-at` and `elt` words pin it down. |
| Entrada `absent` / `absent` input | Dirección nula `0` / Null address `0` | Forth no tiene `null`/`nil`; `0` no apunta a ninguna celda y es el centinela nativo de ausencia, distinto de la secuencia vacía presente / Forth has no `null`/`nil`; `0` points to no cell and is the native absence sentinel, distinct from a present empty sequence. |
| `Node` propio con clave, contador, color e hijos / Own `Node` with key, count, colour and children | Bloque de cinco celdas y la constante `/rb-node` / Five-cell block and the `/rb-node` constant | Forth no declara registros: el reparto lo documenta la cabecera del fuente y lo fijan las palabras de acceso / Forth declares no records: the layout is documented in the source header and pinned by the accessor words. |
| Colores rojo y negro / Red and black colours | `rb-red` = `-1`, `rb-black` = `0` / `rb-red` = `-1`, `rb-black` = `0` | La celda guarda un entero; el color describe el enlace entrante y `0` (falso) coincide con negro en las banderas del lenguaje / The cell holds an integer; the colour describes the incoming link and `0` (false) matches black in the language's flag pair. |
| Hijo ausente / Absent child | Dirección nula `0` (NIL) / Null address `0` (NIL) | `is_red(NIL)` es falso sin caso especial y `rb-free` termina al llegar a `0` / `is_red(NIL)` is false with no special case and `rb-free` stops at `0`. |
| Variables locales del pseudocódigo / Pseudocode local variables | Locales de Gforth `{ … }` / Gforth locals `{ … }` | El módulo declara Gforth 0.7.3 como intérprete; los locales evitan el estado en variables del diccionario que impediría la recursión / The module declares Gforth 0.7.3 as interpreter; locals avoid dictionary-variable state that would prevent recursion. |
| Recursión del pseudocódigo / Pseudocode recursion | `recurse` de Forth / Forth's `recurse` | Es el mecanismo del lenguaje para llamar a la palabra en definición; no hay llamada por nombre / It is the language's mechanism to call the word being defined; there is no call by name. |
| Pruebas con acceso a los detalles internos (Vía A) / Tests accessing internals (Path A) | La suite lee las celdas del nodo y llama a las palabras de paso / The suite reads the node cells and calls the step words | La especificación autoriza la Vía A; `src/` no expone un validador booleano opaco y `test/` comprueba cada invariante sobre las celdas / The specification authorises Path A; `src/` exposes no opaque boolean validator and `test/` checks each invariant on the cells. |
| Emisión in-order / In-order emission | Escritura en una salida preasignada de `n + 1` celdas / Writing into a preallocated `n + 1` cell output | Evita concatenar listas y mantiene la emisión en `O(n)`; la celda 0 es el índice de escritura y queda como longitud / It avoids concatenating lists and keeps emission at `O(n)`; cell 0 is the write index and remains as the length. |
| Validación de entradas / Input validation | Devolver `absent` sin excepciones / Returning `absent` with no exceptions | El contrato prohíbe excepciones de validación; `sift-down` y `heap-build` devuelven `absent` ante entrada ausente o llamada inválida sin mutar / The contract forbids validation exceptions; `sift-down` and `heap-build` return `absent` on absent input or an invalid call without mutating. |
| `src/efficient_sort.ext`, `test/…_test.ext`, `run_tests.ext` | `src/efficient_sort.forth`, `test/efficient-sort-tests.forth`, `test/run-tests.forth` + `test/test.forth` | Extensión y *naming* del lenguaje, y runner casero del repositorio / The language's extension and naming, and the repository's custom runner. |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick-sort` | Entrada ausente / Absent input | Dirección nula `0` / Null address `0` | `0 quick-sort` → `0` |
| `merge-sort` | Entrada ausente / Absent input | Dirección nula `0` / Null address `0` | `0 merge-sort` → `0` |
| `heap-sort` | Entrada ausente / Absent input | Dirección nula `0` / Null address `0` | `0 heap-sort` → `0` |
| `red-black-tree-sort` | Entrada ausente / Absent input | Dirección nula `0` / Null address `0` | `0 red-black-tree-sort` → `0` |
| `sift-down` (superficie de prueba / test surface) | Entrada ausente, `n = 0`, `n > longitud`, `root < 0`, `root >= n` / Absent input, `n = 0`, `n > length`, `root < 0`, `root >= n` | Dirección nula `0`, sin mutar la secuencia / Null address `0`, without mutating the sequence | `arr 0 0 sift-down` → `0` |
| `heap-build` (superficie de prueba / test surface) | Entrada ausente / Absent input | Dirección nula `0` / Null address `0` | `0 heap-build` → `0` |
| Caso ausente / Absent case | Entrada `absent`, distinta de vacío presente / `absent` input, distinct from present empty | Dirección nula `0` frente a una dirección válida con longitud `0` / Null address `0` versus a valid address with length `0` | `0 quick-sort` → `0`; `[] quick-sort` → dirección con longitud `0` |

**ES:** No se usa `Option`/`Maybe`: Forth no lo necesita para distinguir la ausencia, porque la dirección nula ya es un valor imposible para una secuencia presente. Tampoco se inventan centinelas: `-1` y `0` son elementos válidos del dominio y por eso no sirven como indicador.

**EN:** No `Option`/`Maybe` is used: Forth does not need it to distinguish absence, because the null address is already an impossible value for a present sequence. No sentinels are invented either: `-1` and `0` are valid domain elements and therefore cannot serve as indicators.

---

## ✅ Cobertura de pruebas / Test coverage

**ES:** Mapa `unidad/variante → casos aplicables → grupo lógico → archivo/suite → runner`:

- **Ordenamiento y propiedad** — `quick-sort` (in-place), `merge-sort` (nueva secuencia), `heap-sort` (in-place) y `red-black-tree-sort` (nueva secuencia) → las 14 entradas de la tabla (los 11 casos de la especificación, con impar/par, dos elementos y singleton/vacía expandidos) → grupo de ordenamiento → `test/efficient-sort-tests.forth:137` (`run-sort-case`) dirigido por `:163`, `:165`, `:167`, `:169` → `test/run-tests.forth`.
- **Ausencia** — las cuatro operaciones → `absent`, `[]`, `[0]`, `[-1]` → grupo de ausencia → `test/efficient-sort-tests.forth:189` dirigido por `:197`–`:203` → `test/run-tests.forth`.
- **Heap** — `heap-sort` con `heap-build` y `sift-down` → 14 entradas, propiedad padre `>=` hijos tras construir y tras cada extracción, sufijo ordenado y cota prefijo/sufijo → grupo de heap → `test/efficient-sort-tests.forth:238` (`run-heap-case`, con `heap-ok?` en `:211` y `suffix-ok?` en `:221`) dirigido por `:261` → `test/run-tests.forth`.
- **Superficie de prueba** — `sift-down` y `heap-build` → llamadas inválidas, no mutación, vacía y singleton → grupo de bordes → `test/efficient-sort-tests.forth:271` y `:300` → `test/run-tests.forth`.
- **Nodo y árbol LLRB** — `rb-node-init` y `llrb-insert` → las seis secuencias de referencia, con las invariantes comprobadas tras **cada** inserción, más las formas esperadas → grupo de árbol → `test/efficient-sort-tests.forth:350` (`walk`), `:367` (`check-tree`), `:383` (`insert-all`), dirigidos por `:405`, `:414` y `:446` → `test/run-tests.forth`.

**EN:** `unit/variant → applicable cases → logical group → file/suite → runner` map:

- **Sorting and ownership** — `quick-sort` (in-place), `merge-sort` (new sequence), `heap-sort` (in-place) and `red-black-tree-sort` (new sequence) → the 14 table entries (the 11 specification cases, with odd/even, two-element and singleton/empty expanded) → sorting group → `test/efficient-sort-tests.forth:137` (`run-sort-case`) driven by `:163`, `:165`, `:167`, `:169` → `test/run-tests.forth`.
- **Absence** — the four operations → `absent`, `[]`, `[0]`, `[-1]` → absence group → `test/efficient-sort-tests.forth:189` driven by `:197`–`:203` → `test/run-tests.forth`.
- **Heap** — `heap-sort` with `heap-build` and `sift-down` → 14 entries, parent `>=` children after building and after each extraction, sorted suffix and prefix/suffix bound → heap group → `test/efficient-sort-tests.forth:238` (`run-heap-case`, with `heap-ok?` at `:211` and `suffix-ok?` at `:221`) driven by `:261` → `test/run-tests.forth`.
- **Test surface** — `sift-down` and `heap-build` → invalid calls, no mutation, empty and singleton → bounds group → `test/efficient-sort-tests.forth:271` and `:300` → `test/run-tests.forth`.
- **LLRB node and tree** — `rb-node-init` and `llrb-insert` → the six reference sequences, with invariants checked after **every** insertion, plus the expected shapes → tree group → `test/efficient-sort-tests.forth:350` (`walk`), `:367` (`check-tree`), `:383` (`insert-all`), driven by `:405`, `:414` and `:446` → `test/run-tests.forth`.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada / Unordered sequence | Sí / Yes | `test-quick-sort`, `test-merge-sort`, `test-heap-sort`, `test-red-black-tree-sort` (`:163`–`:169`) | `[12 11 13 5 6 7]` → `[5 6 7 11 12 13]` con los cuatro algoritmos / with all four algorithms |
| Secuencia con duplicados / Sequence with duplicates | Sí / Yes | mismos cuatro tests / same four tests | `[4 10 3 5 1 4]` → `[1 3 4 4 5 10]`; frecuencias conservadas / frequencies preserved |
| Todos iguales / All equal | Sí / Yes | mismos cuatro tests / same four tests | `[5 5 5]` → `[5 5 5]` |
| Ascendente / Ascending | Sí / Yes | mismos cuatro tests / same four tests | `[1 2 3 4 5]` → `[1 2 3 4 5]` |
| Secuencia ordenada inversamente / Reverse-ordered sequence | Sí / Yes | mismos cuatro tests / same four tests | `[9 8 7 6 5 4]` → `[4 5 6 7 8 9]` |
| Secuencia de tamaño impar y par / Odd and even sized sequences | Sí / Yes | mismos cuatro tests / same four tests | `[3 1 2]` → `[1 2 3]` y `[4 2 1 3]` → `[1 2 3 4]`, dos entradas / two entries |
| Secuencia con negativos / Sequence with negatives | Sí / Yes | mismos cuatro tests / same four tests | `[0 -5 7 -2 3]` → `[-5 -2 0 3 7]` |
| Dos elementos / Two elements | Sí / Yes | mismos cuatro tests / same four tests | `[2 1]`, `[1 2]`, `[1 1]`, tres entradas / three entries |
| Negativos repetidos / Repeated negatives | Sí / Yes | mismos cuatro tests / same four tests | `[-1 0 -1]` → `[-1 -1 0]` |
| Un solo elemento y vacía / Single element and empty | Sí / Yes | mismos cuatro tests / same four tests | `[1]` → `[1]` y `[]` → `[]`, dos entradas / two entries |
| Entrada ausente, si es representable / Absent input, if representable | Sí / Yes | `test-quick-sort-absent`, `test-merge-sort-absent`, `test-heap-sort-absent`, `test-red-black-tree-sort-absent` (`:197`–`:203`) | `absent` → `absent`, comprobado aparte de `[]`, `[0]` y `[-1]` / checked separately from `[]`, `[0]` and `[-1]` |

**ES:** Además, la suite cubre las invariantes internas que pide la especificación: propiedad de heap y sufijo ordenado tras cada extracción (`test-heap-steps`), bordes y llamadas inválidas de `sift-down` y `heap-build` (`test-sift-down-bounds`, `test-heap-build-edges`), y las invariantes del árbol tras cada inserción —orden ABB con límites de ancestros, raíz negra, ausencia de rojo-rojo, igual altura negra, ausencia de enlace rojo derecho y contadores positivos cuya suma coincide con las inserciones— más las formas de `[1 2]`, `[3 2 1]`, `[3 1 2]` y `[2 2 1 3 2]` (`test-llrb-insert-invariants`, `test-llrb-insert-shapes`, `test-rb-node-init`).

**EN:** In addition, the suite covers the internal invariants the specification asks for: heap property and sorted suffix after each extraction (`test-heap-steps`), bounds and invalid calls of `sift-down` and `heap-build` (`test-sift-down-bounds`, `test-heap-build-edges`), and the tree invariants after every insertion — BST order against ancestor bounds, black root, no red-red links, equal black height, no red right link and positive counts summing to the insertions — plus the shapes of `[1 2]`, `[3 2 1]`, `[3 1 2]` and `[2 2 1 3 2]` (`test-llrb-insert-invariants`, `test-llrb-insert-shapes`, `test-rb-node-init`).

**ES:** El framework cuenta **aserciones**, no escenarios: las 314 de la salida real se reparten en esos grupos, sin casos omitidos.

**EN:** The framework counts **assertions**, not scenarios: the 314 in the real output are spread over those groups, with no omitted cases.

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| `allocate throw` aborta si el montón se agota / `allocate throw` aborts when the heap is exhausted | Sin memoria, la palabra no devuelve un indicador: la excepción termina la interpretación / With no memory, the word returns no indicator: the exception ends interpretation | Es el contrato de `allocate` en Forth; la especificación no pide un caso de fallo por límite de capacidad / This is `allocate`'s contract in Forth; the specification asks for no capacity-limit failure case. |
| Gforth no garantiza *tail call optimization* / Gforth does not guarantee tail call optimisation | Las palabras recursivas consumen pila de retorno proporcional a su profundidad / Recursive words consume return stack proportional to their depth | La profundidad está acotada por diseño: quick recurre sobre la partición menor (`O(log n)`), merge por niveles (`O(log n)`) y el árbol por su altura (`O(log n)` con balance) / Depth is bounded by design: quick recurses on the smaller partition (`O(log n)`), merge by levels (`O(log n)`) and the tree by its height (`O(log n)` when balanced). |
| Los locales `{ … }` son una extensión de Gforth / `{ … }` locals are a Gforth extension | El fuente no carga en un Forth estrictamente estándar / The source does not load in a strictly standard Forth | El módulo declara Gforth 0.7.3 como intérprete, que es el del repositorio; la alternativa sería estado en variables del diccionario, incompatible con la recursión / The module declares Gforth 0.7.3 as its interpreter, which is the repository's; the alternative would be dictionary-variable state, incompatible with recursion. |
| El pivote central determinista admite `O(n²)` / The deterministic middle pivot admits `O(n²)` | Una entrada construida para desbalancear cada partición degrada quick-sort / An input crafted to unbalance every partition degrades quick-sort | Es el peor caso que la especificación reconoce; mediana de tres o pivote aleatorio son alternativas del lector, no garantías / It is the worst case the specification acknowledges; median-of-three or a random pivot are reader alternatives, not guarantees. |

---

## 📝 Notas de implementación / Implementation Notes

### 🧱 Representación y propiedad / Representation and ownership

**ES:** Una secuencia es la dirección de la celda de longitud seguida de los elementos: `seq-len` es `@`, `seq-at` es `1+ cells +` y `elt` es `seq-at @`. Quick y heap ordenan esas mismas celdas y devuelven la dirección recibida, de modo que la suite comprueba la identidad (`res @ work @ =`). Merge y rojo-negro reservan una secuencia nueva —también para cero o un elemento— y la suite comprueba que la dirección difiere y que la entrada no cambió; el llamador libera la salida con `free throw`.

**EN:** A sequence is the address of the length cell followed by the elements: `seq-len` is `@`, `seq-at` is `1+ cells +` and `elt` is `seq-at @`. Quick and heap sort those same cells and return the received address, so the suite checks identity (`res @ work @ =`). Merge and red-black reserve a new sequence — also for zero or one element — and the suite checks that the address differs and that the input did not change; the caller frees the output with `free throw`.

### 💾 Memoria / Memory

**ES:** Todo se reserva en el montón con `allocate throw`. Merge libera el buffer de la mitad izquierda en cada nivel (`merge-ranges`), así que la memoria auxiliar viva es `O(n)` y la asignación acumulada `O(n log n)`. `red-black-tree-sort` reserva la salida de `n + 1` celdas, construye `O(d)` nodos y los libera con `rb-free` antes de devolver, de modo que no retiene el árbol. El heap no reserva nada: trabaja sobre las celdas recibidas.

**EN:** Everything is reserved on the heap with `allocate throw`. Merge frees the left half's buffer at every level (`merge-ranges`), so peak auxiliary memory is `O(n)` and cumulative allocation `O(n log n)`. `red-black-tree-sort` reserves the `n + 1` cell output, builds `O(d)` nodes and frees them with `rb-free` before returning, so it retains no tree. The heap reserves nothing: it works on the received cells.

### 🔁 Recursión y pila / Recursion and stack

**ES:** Las palabras recursivas se declaran con `recurse`, el mecanismo de Forth para llamarse a sí mismas. `quick-sort-impl` recurre solo sobre la partición menor e itera sobre la mayor con un bucle, así que la pila queda en `O(log n)` aunque la partición se desbalancee; `merge-sort-impl` baja por niveles (`O(log n)`); `rb-insert-node` y `append-in-order` bajan por la altura del árbol. Gforth no promete *tail call optimization*, por eso la cota se argumenta por la forma del algoritmo y no por una optimización del compilador.

**EN:** Recursive words are declared with `recurse`, Forth's mechanism for calling themselves. `quick-sort-impl` recurses only on the smaller partition and iterates over the larger with a loop, so the stack stays at `O(log n)` even when the partition is unbalanced; `merge-sort-impl` descends by levels (`O(log n)`); `rb-insert-node` and `append-in-order` descend by the tree's height. Gforth does not promise tail call optimisation, which is why the bound is argued from the algorithm's shape rather than from a compiler optimisation.

### 🌳 El nodo LLRB y sus invariantes / The LLRB node and its invariants

**ES:** El nodo ocupa cinco celdas contiguas en el orden clave, contador, color, hijos. El color describe el **enlace entrante**, no el nodo: la raíz se ennegrece al final de cada inserción (`rb-blacken`) y `rb-red?` trata la dirección nula como negra sin caso especial. La reparación aplica las tres reglas en orden porque una rotación puede exponer la siguiente, y cada una inspecciona el nodo que devolvió la anterior. Un valor repetido no crea nodo: incrementa el contador, y `append-in-order` emite la clave tantas veces como indica ese contador.

**EN:** The node occupies five contiguous cells in key, count, colour, children order. The colour describes the **incoming link**, not the node: the root is blackened at the end of each insertion (`rb-blacken`) and `rb-red?` treats the null address as black with no special case. The repair applies the three rules in order because a rotation can expose the next one, and each inspects the node returned by the previous. A repeated value creates no node: it increments the count, and `append-in-order` emits the key as many times as that count says.

### 🧪 Superficie de prueba de la Vía A / Path A test surface

**ES:** La suite accede directamente a los procedimientos y nodos internos, como autoriza la Vía A. Las palabras que existen para eso son `heap-build`, `sift-down`, `rb-node-init`, `llrb-insert`, `append-in-order` y `rb-free`, más las palabras de representación `seq-len`, `seq-at`, `elt` y `seq-copy`; no son una API de dominio y `src/` no expone ningún validador booleano opaco. `sift-down` documenta su precondición `0 <= root < n <= longitud` y devuelve `absent` sin mutar cuando no se cumple, que es lo que comprueban las llamadas inválidas de la suite.

**EN:** The suite accesses internal procedures and nodes directly, as Path A authorises. The words that exist for that are `heap-build`, `sift-down`, `rb-node-init`, `llrb-insert`, `append-in-order` and `rb-free`, plus the representation words `seq-len`, `seq-at`, `elt` and `seq-copy`; they are not a domain API and `src/` exposes no opaque boolean validator. `sift-down` documents its `0 <= root < n <= length` precondition and returns `absent` without mutating when it does not hold, which is what the suite's invalid calls check.

### 🧷 Cómo funciona la suite / How the suite works

**ES:** `test/efficient-sort-tests.forth` guarda 14 entradas en `case-table` (salida esperada, entrada, nombre y longitud) y un único ejecutor, `run-sort-case`, reproduce cada entrada para cada algoritmo: comprueba secuencia presente, orden, longitud y frecuencias, y luego la propiedad que corresponda —identidad para quick y heap, contenedor distinto y entrada intacta para merge y rojo-negro—. Los grupos de ausencia, heap, bordes y árbol añaden sus propias aserciones. `test/test.forth` cuenta aserciones, imprime el fallo con su etiqueta y termina con `1 (bye)` si hubo alguno, así que el fallo llega al proceso.

**EN:** `test/efficient-sort-tests.forth` keeps 14 entries in `case-table` (expected output, input, name and length) and a single driver, `run-sort-case`, replays each entry for each algorithm: it checks present sequence, order, length and frequencies, then the ownership property that applies — identity for quick and heap, a different container and an intact input for merge and red-black —. The absence, heap, bounds and tree groups add their own assertions. `test/test.forth` counts assertions, prints the failure with its label and ends with `1 (bye)` when any failed, so the failure reaches the process.

### 🚫 Caso ausente / Absent case

**ES:** La ausencia usa la dirección nula `0`, declarada en la cabecera del fuente. Es distinta de la secuencia vacía presente, que conserva su celda de longitud con valor `0` y sigue siendo una dirección válida. Por eso `absent` no necesita `Option`/`Maybe`: el dominio de valores de una secuencia presente no incluye `0`. La suite comprueba la ausencia por separado de `[]`, `[0]` y `[-1]`.

**EN:** Absence uses the null address `0`, declared in the source header. It is distinct from the present empty sequence, which keeps its length cell at `0` and remains a valid address. That is why `absent` needs no `Option`/`Maybe`: the value domain of a present sequence does not include `0`. The suite checks absence separately from `[]`, `[0]` and `[-1]`.

### 📁 Desviación de ubicación y nombres / Location and naming deviation

**ES:** La especificación espera `src/efficient_sort.ext`, `test/efficient_sort_test.ext` y `test/run_tests.ext`. Forth usa la extensión `.forth` y el *naming* `kebab-case` (`efficient-sort-tests.forth`), que es la convención del lenguaje y la que ya seguían `data_structures_basics/` y `numbers/`. El punto de entrada **sí** existe y se añade `test/test.forth` con el framework, igual que en esos módulos.

**EN:** The specification expects `src/efficient_sort.ext`, `test/efficient_sort_test.ext` and `test/run_tests.ext`. Forth uses the `.forth` extension and `kebab-case` naming (`efficient-sort-tests.forth`), the language convention already followed by `data_structures_basics/` and `numbers/`. The entry point **does** exist and `test/test.forth` is added with the framework, as in those modules.

### 🌐 Otras implementaciones / Other implementations

Este proyecto también está implementado en otros lenguajes. Explora el [repositorio principal](https://github.com/yorche3/programming_languages) para ver todas las versiones.

This project is also implemented in other languages. Explore the [main repository](https://github.com/yorche3/programming_languages) to see all the versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] La suite nativa se ejecutó y su salida real está copiada en este README / Native suite was executed and its real output is copied into this README.
- [x] _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado / _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example.
- [x] Cada caso de la especificación tiene su fila en _Cobertura de pruebas_ (o `Omitido` con razón) / Each specification case has its row in _Test coverage_ (or `Omitted` with reason).
- [x] Cada desviación del pseudocódigo, representación o ubicación esperada está en _Adaptaciones idiomáticas_ / Each deviation from pseudocode, representation or expected location is in _Idiomatic adaptations_.
- [x] Cada operación con fallo posible y su coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_ / Each fallible operation and its actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] No hay rutas absolutas del autor, credenciales ni salidas inventadas / No author absolute paths, credentials, or fabricated outputs.
- [x] Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe / Relative links resolve within the repository and the document is bilingual.
- [x] Ninguna sección repite en bloque lo que ya dice la especificación / No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`implementations/08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Acta de evidencia / Evidence record | [`docs/evidence/algorithms/efficient_sort/forth.md`](../../../../docs/evidence/algorithms/efficient_sort/forth.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`../data_structures_basics/README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`../../foundations/numbers/README.md`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Plantilla del README / README template | [`README_Template.md`](../../../../docs/README_Template.md) |
| Documentación oficial del lenguaje / Language official docs | [Gforth Manual](https://gforth.org/manual/) |

---

*[← Volver a Algorithms Pure](../README.md) | [↑ Volver a Forth Core](../../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*
