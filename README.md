# Two-Dimensional 0-1 Knapsack Benchmark (C++17)

Exact C++17 implementations and empirical benchmarking suite for the **Two-Dimensional 0-1 Knapsack Problem (2D-KP)** with weight and volume capacity constraints.

## Problem Definition

Given $n$ items, where each item $i \in \{1, \dots, n\}$ has positive integer weight $w_i$, volume $v_i$, and value $p_i$, along with integer knapsack capacities $W$ (weight) and $V$ (volume), find a subset $S \subseteq \{1, \dots, n\}$ that maximizes total profit:

$$\max \sum_{i \in S} p_i \quad \text{subject to} \quad \sum_{i \in S} w_i \le W, \quad \sum_{i \in S} v_i \le V$$

The repository implements three exact algorithms for comparison, paired with CLI tools for instance generation and batch timing, plus Python scripts for statistical analysis and plotting.

## Architecture & Directory Layout

```txt
c-dynamic-programming-algorithms/
├── include/
│   └── common.hpp                  # Shared structs (Item, Instance, Solution), I/O, timing, density helpers
├── src/
│   ├── algorithms/
│   │   ├── mochila_dp.cpp          # Sparse Dynamic Programming with 2D Fenwick dominance pruning
│   │   ├── mochila_bt.cpp          # Depth-first Backtracking with suffix-sum upper-bound pruning
│   │   └── mochila_bb.cpp          # Depth-first Branch-and-Bound with 1D fractional relaxations
│   └── tools/
│       ├── gerador_instancias.cpp  # Uniform random instance generator (mt19937)
│       ├── run_experiments.cpp     # Batch experiment runner with per-run timeout and CSV logging
│       └── menu.cpp                # Interactive terminal menu wrapping ./bin/* executables
├── scripts/
│   ├── analyze_results.py          # Single-CSV summary and Friedman/Wilcoxon hypothesis tests
│   └── full_analysis.py            # Multi-CSV tables, log-scale plots, and static HTML dashboard
├── data/
│   ├── instances/                  # Sample benchmark instances (4 files)
│   └── results/                    # Recorded benchmark CSV datasets (3 files)
├── reports/                        # Generated dashboard.html, tables/, presentation_tables/, plots/
├── .gitignore
├── Makefile
└── requirements.txt
```

Compiled binaries are emitted to `./bin/` (git-ignored).

### Execution Flow

1. `gerador_instancias` (or `run_experiments` internally) writes problem instances to `data/instances/`.
2. `run_experiments` invokes `./bin/mochila_dp`, `./bin/mochila_bt`, and `./bin/mochila_bb` sequentially as subprocesses wrapped in `timeout 7200s` and writes per-run profit, chosen items, elapsed time, and exit status to a CSV in `data/results/`.
3. `scripts/full_analysis.py` (or `scripts/analyze_results.py`) aggregates the CSV files and writes statistical summaries, Friedman/Wilcoxon test tables, PNG/SVG charts, and `reports/dashboard.html`.

## Technical Decisions

### 1. Sparse Dynamic Programming (`src/algorithms/mochila_dp.cpp`)
- **Bit-packed sparse state map:** Stores only reachable `(weight, volume)` states in `std::unordered_map<std::uint64_t, State>` using key `(uint32_t)weight << 32 | (uint32_t)volume`, avoiding upfront $O(W \cdot V)$ table allocation when capacities are large (e.g., $10^6$ or $10^9$).
- **Parent-pointer arena:** Records transitions in a flat `std::vector<ParentNode>` instead of storing a chosen-item vector per state.
- **2D dominance pruning:** Whenever `states.size() > 200000` and `itemPos % 5 == 4`, `pruneDominated` sorts active states by `(weight, volume)` and scans with a `FenwickMax` (Binary Indexed Tree over `[0..V]`) to discard states `(w, v, val)` dominated by an earlier state `(w' <= w, v' <= v, val' >= val)`.

### 2. Backtracking with Pruning (`src/algorithms/mochila_bt.cpp`)
- **Normalized density ordering:** Sorts items descending by $p_i / (w_i / W + v_i / V)$ (`normalizedDensity`) before recursion to find higher feasible profits early.
- **Feasibility and suffix pruning:** Stops branching immediately when `weight > W || volume > V` or when `value + suffixValue[pos] <= bestValue`.

### 3. Depth-First Branch-and-Bound (`src/algorithms/mochila_bb.cpp`)
- **Greedy warm start:** Runs `greedyInitialSolution()` along the normalized-density order before search begins so `bestValue` starts at a feasible lower bound rather than `0`.
- **Dual 1D fractional upper bounds:** Pre-sorts two auxiliary index views (`weightOrder` by $p_i / w_i$, `volumeOrder` by $p_i / v_i$). At each node, computes `min(value + suffixValue[pos], boundByWeight, boundByVolume)` using 1D fractional knapsack relaxations; prunes if `upperBound <= bestValue`. Always returns a valid 0-1 integer solution.

### 4. Subprocess Isolation & Statistical Pipeline (`src/tools/run_experiments.cpp`, `scripts/`)
- **Timeout isolation:** Each solver runs in an external process (`popen`) with `timeout 7200s`; if it exits with `124`, the runner records `status=timeout` and continues to the next run.
- **Non-parametric statistical tests:** `scripts/full_analysis.py` and `scripts/analyze_results.py` run Friedman tests across the three algorithms and pairwise Wilcoxon signed-rank tests (`scipy.stats`), alongside cross-solver optimal profit verification (`profit_consistency.csv`).

## Prerequisites & Environment Variables

### Prerequisites
- `g++` with C++17 support
- `make`
- Linux or WSL (required by `src/tools/run_experiments.cpp` for `<sys/wait.h>` and POSIX `timeout`, and by `src/tools/menu.cpp` shell quoting)
- Python 3 with `pip` (required only for the analysis scripts in `scripts/`)

### Environment Variables
No environment variables or `.env` files are used or required by any C++ binary or Python script. All parameters, paths, and random seeds are supplied through CLI flags or interactive prompts.

## Installation, Build & Run Commands

### 1. Clone and install Python dependencies

```bash
git clone https://github.com/wendelcso/c-dynamic-programming-algorithms.git
cd c-dynamic-programming-algorithms
python3 -m pip install -r requirements.txt
```

`requirements.txt` installs `pandas`, `scipy`, `matplotlib`, and `seaborn`.

### 2. Build targets (`Makefile`)

Compile all C++17 binaries into `./bin/`:

```bash
make
```

Recipe commands are prefixed with `@` so compiler invocations are not echoed to stdout. Available targets:

| Target | Action |
| :--- | :--- |
| `make` / `make all` | Builds all six executables (`bdp`, `bbt`, `bbb`, `bgen`, `bexp`, `bmenu`) into `./bin/` |
| `make bdp` | Builds `./bin/mochila_dp` |
| `make bbt` | Builds `./bin/mochila_bt` |
| `make bbb` | Builds `./bin/mochila_bb` |
| `make bgen` | Builds `./bin/gerador_instancias` |
| `make bexp` | Builds `./bin/run_experiments` |
| `make bmenu` | Builds `./bin/menu` |
| `make menu` | Runs `all` and launches `./bin/menu` |
| `make run` | Runs `./bin/menu` if already built; prints an error message and exits `1` if missing |
| `make analysis` | Runs `python3 scripts/full_analysis.py data/results --out-dir reports` |
| `make clean` | Deletes all files inside `./bin/` |

### 3. Input file format

Line 1 contains `W V` (non-negative integers). Each subsequent line contains one item as positive integers `weight volume value`:

```txt
10 9
6 3 10
3 4 14
4 2 16
2 5 9
```

### 4. Running the tools and solvers

**Interactive menu:**

```bash
make menu
# Or, if already built:
make run
# Or directly:
./bin/menu
```

**Single solver execution (using the 4-item example saved as `example.txt`):**

```bash
./bin/mochila_dp example.txt
./bin/mochila_bt example.txt
./bin/mochila_bb example.txt
```

Output (`1`-based item indices):

```txt
Algoritmo: Programacao Dinamica
Lucro maximo: 30
Itens escolhidos: 2 3
Tempo: 0.000023777 segundos
```

Sample 1,000-item benchmark instances are also available under `data/instances/` (e.g., `data/instances/n1000_w100_v100_r1.txt`).

**Instance generator:**

```bash
./bin/gerador_instancias <output.txt> <n> <W> <V> [seed] [max_item_weight] [max_item_volume] [max_value]
```

Example:

```bash
./bin/gerador_instancias data/instances/sample.txt 50 100 100 42
```

Defaults when omitted: `seed` from `std::random_device`, `max_item_weight = max(1, W)`, `max_item_volume = max(1, V)`, `max_value = 1000`.

**Batch experiment runner:**

```bash
./bin/run_experiments --n 10,20,30 --w 50,100 --v 50,100 --reps 10 --out data/results/resultados.csv [--seed 123]
```

Defaults: `--reps 10`, `--out data/results/resultados.csv`, `--seed` from `std::random_device`. Output CSV columns:

```txt
n,W,V,rep,instance,algorithm,profit,chosen_items,time_seconds,time_unit,status
```

**Statistical analysis & plotting:**

```bash
# Analyze all CSVs in data/results/ and output to reports/
make analysis

# Analyze specific CSV file(s)
python3 scripts/full_analysis.py data/results/CSV_100a1000.csv --out-dir reports

# Generate lightweight summary and hypothesis tests only
python3 scripts/analyze_results.py data/results/CSV_100a1000.csv --out-dir reports/analysis
```

## Screenshots & Media

> Replace the placeholders below with captures from your local environment before publishing. Generated chart PNG/SVG files and `reports/dashboard.html` are already present in `reports/`.

- **Interactive CLI Menu (`make run`)**
  `<!-- TODO: Add GIF at docs/media/menu-demo.gif -->`
  `![Interactive CLI Menu](docs/media/menu-demo.gif)`

- **Generated HTML Dashboard (`reports/dashboard.html`)**
  `<!-- TODO: Add screenshot at docs/media/dashboard-preview.png -->`
  `![Analysis Dashboard Preview](docs/media/dashboard-preview.png)`

- **Runtime Scaling Plots (`reports/plots/*.png`)**
  `<!-- TODO: Add screenshot at docs/media/runtime-comparison.png -->`
  `![Runtime Comparison Plot](docs/media/runtime-comparison.png)`

## Limitations & Next Steps

### Current Limitations
- **POSIX dependency:** `src/tools/run_experiments.cpp` relies on POSIX `<sys/wait.h>` and the `timeout` utility, and `src/tools/menu.cpp` uses single-quoted shell commands; Windows execution requires WSL.
- **No automated test suite:** There are no C++ unit or integration tests in the repository; solver equivalence is currently verified empirically via `reports/tables/profit_consistency.csv`.
- **Single-threaded execution:** Both the individual solvers and the batch experiment runner execute sequentially on one thread.
- **Memory scaling in DP:** In `src/algorithms/mochila_dp.cpp`, `FenwickMax` allocates `std::vector<long long>` of size `V + 1` whenever pruning triggers (`states.size() > 200000`), and the `parents` arena grows append-only without dead-node compaction. For very large `V`, pruning incurs $O(V)$ memory overhead.
- **Hardcoded timeout:** `ALGORITHM_TIMEOUT_SECONDS` is compiled as a constant (`7200` seconds) in `src/tools/run_experiments.cpp` with no CLI flag override.
- **Portuguese CLI & report labels:** Solver stdout labels, interactive menu prompts, and `scripts/full_analysis.py` output column headers are written in Brazilian Portuguese.

### Next Steps
- Add a C++ unit test suite covering capacity edge cases (`W = 0`, `V = 0`, single-item fit) and randomized cross-solver equivalence assertions.
- Compress volume coordinates inside `pruneDominated` in `src/algorithms/mochila_dp.cpp` so `FenwickMax` allocates $O(\text{active states})$ rather than $O(V)$.
- Expose `--timeout` as a CLI option in `src/tools/run_experiments.cpp`.
- Parallelize independent `(n, W, V, rep)` executions in `run_experiments` across worker threads.
- Provide native cross-platform subprocess timeout handling so `run_experiments` runs on Windows without WSL.
