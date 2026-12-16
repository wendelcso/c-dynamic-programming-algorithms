CXX := g++
CXXFLAGS := -std=c++17 -O2 -Wall -Wextra -pedantic -Iinclude
BUILD_DIR := build

.PHONY: all clean

all: $(BUILD_DIR)/mochila_dp $(BUILD_DIR)/mochila_bt $(BUILD_DIR)/mochila_bb $(BUILD_DIR)/gerador_instancias $(BUILD_DIR)/run_experiments $(BUILD_DIR)/menu

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/mochila_dp: src/algorithms/mochila_dp.cpp include/common.hpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $< -o $@

$(BUILD_DIR)/mochila_bt: src/algorithms/mochila_bt.cpp include/common.hpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $< -o $@

$(BUILD_DIR)/mochila_bb: src/algorithms/mochila_bb.cpp include/common.hpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $< -o $@

$(BUILD_DIR)/gerador_instancias: src/tools/gerador_instancias.cpp include/common.hpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $< -o $@

$(BUILD_DIR)/run_experiments: src/tools/run_experiments.cpp include/common.hpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $< -o $@

$(BUILD_DIR)/menu: src/tools/menu.cpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $< -o $@

clean:
	rm -rf $(BUILD_DIR)
