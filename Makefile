.PHONY: all bdp dp bbt bt bbb bb bgen bexp bmenu menu analysis clean

CXX = g++
CXXFLAGS = -std=c++17 -O2 -Wall -Wextra -pedantic
INSTANCE ?= data/instances/n1000_w100_v100_r1.txt

all: bdp bbt bbb bgen bexp bmenu

bdp:
	@mkdir -p bin
	$(CXX) $(CXXFLAGS) -I./include ./src/algorithms/mochila_dp.cpp -o ./bin/mochila_dp

dp: bdp
	./bin/mochila_dp $(INSTANCE)

bbt:
	@mkdir -p bin
	$(CXX) $(CXXFLAGS) -I./include ./src/algorithms/mochila_bt.cpp -o ./bin/mochila_bt

bt: bbt
	./bin/mochila_bt $(INSTANCE)

bbb:
	@mkdir -p bin
	$(CXX) $(CXXFLAGS) -I./include ./src/algorithms/mochila_bb.cpp -o ./bin/mochila_bb

bb: bbb
	./bin/mochila_bb $(INSTANCE)

bgen:
	@mkdir -p bin
	$(CXX) $(CXXFLAGS) -I./include ./src/tools/gerador_instancias.cpp -o ./bin/gerador_instancias

bexp:
	@mkdir -p bin
	$(CXX) $(CXXFLAGS) -I./include ./src/tools/run_experiments.cpp -o ./bin/run_experiments

bmenu:
	@mkdir -p bin
	$(CXX) $(CXXFLAGS) ./src/tools/menu.cpp -o ./bin/menu

menu: all
	./bin/menu

analysis:
	python3 scripts/full_analysis.py data/results --out-dir reports

clean:
	@rm -rf ./bin/*
