# Mochila 0-1 com Duas Restrições (Peso e Volume)

Implementação em C++17 para análise comparativa de três abordagens exatas aplicadas ao problema da **Mochila 0-1 Bidimensional** (sem repetição, sujeita simultaneamente às capacidades máximas de peso $W$ e volume $V$), acompanhada de gerador de instâncias, executor automatizado de benchmarks e pipeline de análise estatística em Python.

## Algoritmos Implementados

| Algoritmo | Arquivo | Estratégia e Otimizações |
| :--- | :--- | :--- |
| **Programação Dinâmica Esparsa** | `src/algorithms/mochila_dp.cpp` | Mantém apenas estados não dominados com poda de dominância 2D via árvore de Fenwick (BIT) |
| **Backtracking com Poda** | `src/algorithms/mochila_bt.cpp` | Busca em profundidade com poda por viabilidade (peso/volume) e por cota superior |
| **Branch-and-Bound** | `src/algorithms/mochila_bb.cpp` | Busca *Best-First* com fila de prioridade e limite superior por relaxação fracionária |

## Estrutura do Projeto

```txt
c-dynamic-programming-algorithms/
├── include/
│   └── common.hpp                  # Estruturas compartilhadas e leitura de instâncias
├── src/
│   ├── algorithms/
│   │   ├── mochila_dp.cpp          # Solucionador por Programação Dinâmica Esparsa
│   │   ├── mochila_bt.cpp          # Solucionador por Backtracking com poda
│   │   └── mochila_bb.cpp          # Solucionador por Branch-and-Bound
│   └── tools/
│       ├── gerador_instancias.cpp  # Gerador de instâncias aleatórias
│       ├── run_experiments.cpp     # Runner automatizado de experimentos em CSV
│       └── menu.cpp                # Interface interativa de terminal
├── scripts/
│   ├── analyze_results.py          # Resumo estatístico e testes de Friedman/Wilcoxon
│   └── full_analysis.py            # Pipeline completo de tabelas, gráficos e dashboard HTML
├── data/
│   ├── instances/                  # Instâncias de benchmark de exemplo
│   └── results/                    # Conjuntos de resultados experimentais em CSV
├── reports/                        # Dashboard HTML, gráficos (PNG/SVG) e tabelas geradas
├── .gitignore
├── Makefile
└── requirements.txt
```

> Os binários compilados são gerados na pasta `./bin/` (ignorada pelo Git).

## Pré-requisitos

- **Compilador C++:** `g++` com suporte a C++17
- **Build:** `make`
- **Sistema operacional:** Linux ou WSL (utilizado pelo `run_experiments` para controle de *timeout* POSIX e captura de execução)
- **Análise estatística (opcional):** Python 3 com as bibliotecas listadas em `requirements.txt` (`pandas`, `scipy`, `matplotlib`, `seaborn`)

## Compilação e Alvos do `Makefile`

Para compilar todos os executáveis em `./bin/`:

```bash
make
```

Alvos disponíveis no `Makefile`:

| Alvo | Descrição |
| :--- | :--- |
| `make` / `make all` | Compila todos os executáveis (`bdp`, `bbt`, `bbb`, `bgen`, `bexp`, `bmenu`) |
| `make bdp` | Compila apenas o solucionador de Programação Dinâmica (`./bin/mochila_dp`) |
| `make bbt` | Compila apenas o solucionador de Backtracking (`./bin/mochila_bt`) |
| `make bbb` | Compila apenas o solucionador de Branch-and-Bound (`./bin/mochila_bb`) |
| `make bgen` | Compila apenas o gerador de instâncias (`./bin/gerador_instancias`) |
| `make bexp` | Compila apenas o executor de experimentos (`./bin/run_experiments`) |
| `make bmenu` | Compila apenas o menu interativo (`./bin/menu`) |
| `make menu` | Compila tudo e inicia o menu interativo no terminal (`./bin/menu`) |
| `make run` | Executa `./bin/menu` se já estiver compilado (exibe erro caso não exista) |
| `make analysis` | Executa `scripts/full_analysis.py` sobre `data/results` e salva em `reports/` |
| `make clean` | Remove todos os binários gerados em `./bin/` |

## Formato da Instância

A primeira linha contém a capacidade máxima de peso `W` e de volume `V`. Cada linha seguinte representa um item no formato `peso volume valor`:

```txt
10 9
6 3 10
3 4 14
4 2 16
2 5 9
```

## Como Executar

### 1. Menu interativo

```bash
make menu
```

Ou diretamente após compilar (com `make run` ou `./bin/menu`):

```bash
make run
# ou: ./bin/menu
```

Opções disponíveis no menu:
1. Gerar uma instância informando quantidade de itens, capacidades máximas (`W`, `V`) e limites dos itens.
2. Executar um algoritmo específico (1: Programação Dinâmica, 2: Backtracking, 3: Branch-and-Bound).
3. Executar os três algoritmos sobre a mesma instância.
4. Executar experimentos em lote e gerar o CSV com 10 instâncias aleatórias por combinação.

### 2. Execução direta dos algoritmos

Passando o arquivo `exemplo.txt` com os 4 itens mostrados anteriormente:

```bash
./bin/mochila_dp exemplo.txt
./bin/mochila_bt exemplo.txt
./bin/mochila_bb exemplo.txt
```

Exemplo de saída:

```txt
Algoritmo: Programacao Dinamica
Lucro maximo: 30
Itens escolhidos: 2 3
Tempo: 0.000023777 segundos
```

Os índices dos itens escolhidos iniciam em `1`. Há também instâncias prontas para benchmark em `data/instances/` (por exemplo, `data/instances/n1000_w100_v100_r1.txt`).

### 3. Gerador de instâncias

```bash
./bin/gerador_instancias data/instances/teste.txt 50 100 100 42
```

Assinatura completa dos parâmetros:

```txt
./bin/gerador_instancias <saida.txt> <n> <W> <V> [seed] [peso_item_max] [volume_item_max] [valor_max]
```

### 4. Experimentos em lote e geração de CSV

```bash
./bin/run_experiments --n 10,20,30 --w 50,100 --v 50,100 --reps 10 --out data/results/resultados.csv
```

Teste rápido para validar a geração do CSV:

```bash
make
./bin/run_experiments --n 5 --w 20 --v 20 --reps 1 --out data/results/teste.csv
cat data/results/teste.csv
```

Detalhes de execução:
- Quando `--seed` não é informada, as instâncias são geradas aleatoriamente (modo padrão usado pelo menu com 10 repetições por combinação `n × W × V`); a seed é utilizada apenas internamente e não é gravada no CSV.
- Colunas do CSV gerado:

```txt
n,W,V,rep,instance,algorithm,profit,chosen_items,time_seconds,time_unit,status
```

- Cada execução individual possui limite de **2 horas** (7.200 s). Caso ultrapasse esse tempo, o processo é interrompido, a coluna `status` recebe `timeout` e o runner avança para a próxima execução.

## Análise Estatística, Gráficos e Dashboard

Instale as dependências Python:

```bash
python3 -m pip install -r requirements.txt
```

Para executar o pipeline completo em todos os CSVs de `data/results/`:

```bash
make analysis
```

Ou informando um ou mais arquivos CSV específicos:

```bash
python3 scripts/full_analysis.py data/results/CSV_100a1000.csv --out-dir reports
```

Para gerar apenas um resumo estatístico rápido e os testes de hipótese:

```bash
python3 scripts/analyze_results.py data/results/CSV_100a1000.csv --out-dir reports/analysis
```

Principais artefatos gerados em `reports/`:
- `reports/dashboard.html`: dashboard estático consolidando tabelas, testes e gráficos
- `reports/tables/summary_by_combination.csv`: média, mediana, desvio padrão, mínimo e máximo por combinação
- `reports/tables/summary_global.csv`: resumo global por algoritmo
- `reports/tables/mean_time_ratios.csv`: razões de tempo médio entre os algoritmos
- `reports/tables/fastest_by_combination.csv`: algoritmo mais rápido por combinação
- `reports/tables/profit_consistency.csv`: verificação de consistência do lucro ótimo entre os algoritmos
- `reports/tables/statistical_tests.csv`: testes não paramétricos de Friedman e Wilcoxon
- `reports/presentation_tables/*`: tabelas formatadas em CSV, HTML e SVG para apresentação
- `reports/plots/*.png` e `*.svg`: gráficos comparativos em escala logarítmica

As tabelas geradas pela análise utilizam cabeçalhos em português do Brasil (como `tempo_medio`, `tempo_mediano`, `desvio_padrao_tempo`, `algoritmo_mais_rapido` e `valor_p`).

## Observação sobre Branch-and-Bound

O algoritmo de Branch-and-Bound sempre retorna uma solução inteira válida **0-1**. A relaxação fracionária é empregada exclusivamente para calcular a cota superior (*upper bound*) e podar ramos da árvore de busca que não conseguem superar a melhor solução inteira já encontrada.
