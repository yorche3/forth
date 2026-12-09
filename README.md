# Forth

Proyectos en **Forth** (Gforth), interpretados directamente con `gforth`.

---

## 📂 Módulos / Modules

| Módulo | Descripción |
|--------|-------------|
| [`core/foundations/`](core/foundations/) | **Fase 0 — Fundamentos**: `hello_world`, `hello_user`, `calculator`, `numbers` |
| [`core/algorithms/`](core/algorithms/) | **Fase 1 — Algoritmos Puros**: `naive_sort`, `data_structures_basics`, `data_structures_advanced`, `efficient_sort` |

---

### ▶️ Comenzar / Getting Started

```bash
# Numbers Tests
cd core/foundations/numbers/test
gforth run-tests.forth

# Naive Sort Tests
cd core/algorithms/naive_sort/test
gforth run-tests.forth

# Data Structures Basics Tests
cd core/algorithms/data_structures_basics/test
gforth run-tests.forth

# Data Structures Advanced Tests
cd core/algorithms/data_structures_advanced/test
gforth run-tests.forth

# Efficient Sort Tests
cd core/algorithms/efficient_sort/test
gforth run-tests.forth
```
