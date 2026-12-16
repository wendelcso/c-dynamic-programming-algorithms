.PHONY: all bdp bbt bbb bgen bexp bmenu menu run analysis clean

all: bdp bbt bbb bgen bexp bmenu

bdp:
	@mkdir -p bin
	@g++ -std=c++17 -O2 -Wall -Wextra -pedantic -I./include ./src/algorithms/mochila_dp.cpp -o ./bin/mochila_dp

bbt:
	@mkdir -p bin
	@g++ -std=c++17 -O2 -Wall -Wextra -pedantic -I./include ./src/algorithms/mochila_bt.cpp -o ./bin/mochila_bt

bbb:
	@mkdir -p bin
	@g++ -std=c++17 -O2 -Wall -Wextra -pedantic -I./include ./src/algorithms/mochila_bb.cpp -o ./bin/mochila_bb

bgen:
	@mkdir -p bin
	@g++ -std=c++17 -O2 -Wall -Wextra -pedantic -I./include ./src/tools/gerador_instancias.cpp -o ./bin/gerador_instancias

bexp:
	@mkdir -p bin
	@g++ -std=c++17 -O2 -Wall -Wextra -pedantic -I./include ./src/tools/run_experiments.cpp -o ./bin/run_experiments

bmenu:
	@mkdir -p bin
	@g++ -std=c++17 -O2 -Wall -Wextra -pedantic ./src/tools/menu.cpp -o ./bin/menu

menu: all
	@./bin/menu

run:
	@if [ -x ./bin/menu ]; then ./bin/menu; else echo "Erro: arquivo ./bin/menu nao encontrado. Execute 'make' primeiro."; exit 1; fi

analysis:
	@python3 scripts/full_analysis.py data/results --out-dir reports

clean:
	@rm -rf ./bin/*
