# Makefile for Statistical Data Generator
# Modern C++ Implementation
# Version 1.0.0

###############################################################################
# Compiler Settings
###############################################################################

CXX = g++
CXXFLAGS = -std=c++14 -Wall -Wextra -O3
TARGET = generate_data
SOURCE = generate_data.cpp
TEST_SCRIPT = test_all_models.sh

# Color output
RED = \033[0;31m
GREEN = \033[0;32m
YELLOW = \033[1;33m
BLUE = \033[0;34m
NC = \033[0m # No Color

###############################################################################
# Main Targets
###############################################################################

.PHONY: all debug release test quick-test clean install uninstall help

# Default target
all: $(TARGET)
	@echo "$(GREEN)✓ Build complete!$(NC)"
	@echo "Run './$(TARGET) --help' for usage information"

# Standard compilation
$(TARGET): $(SOURCE)
	@echo "$(BLUE)Building $(TARGET)...$(NC)"
	$(CXX) $(CXXFLAGS) -o $(TARGET) $(SOURCE)

# Debug version with sanitizers
debug: CXXFLAGS = -std=c++14 -g -Wall -Wextra -Wpedantic -fsanitize=address -fsanitize=undefined
debug: clean
	@echo "$(YELLOW)Building DEBUG version...$(NC)"
	$(CXX) $(CXXFLAGS) -o $(TARGET)_debug $(SOURCE)
	@echo "$(GREEN)✓ Debug build complete: $(TARGET)_debug$(NC)"

# Optimized release version
release: CXXFLAGS = -std=c++14 -O3 -DNDEBUG -march=native -mtune=native -flto
release: clean
	@echo "$(BLUE)Building RELEASE version with optimizations...$(NC)"
	$(CXX) $(CXXFLAGS) -o $(TARGET) $(SOURCE)
	strip $(TARGET)
	@echo "$(GREEN)✓ Release build complete (optimized & stripped)$(NC)"

###############################################################################
# Testing Targets
###############################################################################

# Run full test suite
test: $(TARGET)
	@echo "$(BLUE)Running full test suite...$(NC)"
	@chmod +x $(TEST_SCRIPT)
	@./$(TEST_SCRIPT)

# Quick test (fast validation)
quick-test: $(TARGET)
	@echo "$(YELLOW)Running quick tests...$(NC)"
	@chmod +x $(TEST_SCRIPT)
	@./$(TEST_SCRIPT) --quick

# Compile and test
test-all: release
	@echo "$(BLUE)Running tests with optimized build...$(NC)"
	@chmod +x $(TEST_SCRIPT)
	@./$(TEST_SCRIPT)

# Run tests with verbose output
test-verbose: $(TARGET)
	@echo "$(BLUE)Running tests with verbose output...$(NC)"
	@chmod +x $(TEST_SCRIPT)
	@./$(TEST_SCRIPT) --verbose

###############################################################################
# Installation Targets
###############################################################################

# Install to system (requires sudo)
install: release
	@echo "$(BLUE)Installing $(TARGET) to /usr/local/bin/...$(NC)"
	sudo install -m 755 $(TARGET) /usr/local/bin/$(TARGET)
	@echo "$(GREEN)✓ Installation complete!$(NC)"
	@echo "You can now run '$(TARGET)' from anywhere"

# Uninstall from system (requires sudo)
uninstall:
	@echo "$(YELLOW)Removing $(TARGET) from /usr/local/bin/...$(NC)"
	sudo rm -f /usr/local/bin/$(TARGET)
	@echo "$(GREEN)✓ Uninstallation complete$(NC)"

###############################################################################
# Cleaning Targets
###############################################################################

# Clean build artifacts
clean:
	@echo "$(YELLOW)Cleaning build artifacts...$(NC)"
	rm -f $(TARGET) $(TARGET)_debug
	rm -f *.o *.out
	@echo "$(GREEN)✓ Clean complete$(NC)"

# Deep clean (includes test outputs)
distclean: clean
	@echo "$(YELLOW)Deep cleaning (including test outputs)...$(NC)"
	rm -rf test_output/
	rm -f *.txt
	rm -f *.dat
	rm -f *.log
	@echo "$(GREEN)✓ Deep clean complete$(NC)"

###############################################################################
# Documentation Targets
###############################################################################

# View main documentation
docs:
	@if command -v less > /dev/null; then \
		less STATISTICAL_MODELS.md; \
	else \
		cat STATISTICAL_MODELS.md; \
	fi

# View test documentation
test-docs:
	@if command -v less > /dev/null; then \
		less TEST_DOCUMENTATION.md; \
	else \
		cat TEST_DOCUMENTATION.md; \
	fi

###############################################################################
# Development Targets
###############################################################################

# Run with example parameters
run-example: $(TARGET)
	@echo "$(BLUE)Running example: Normal distribution (μ=0, σ=1, n=1000)$(NC)"
	./$(TARGET) --model normal 0 1 --count 1000 --output example_output.txt
	@echo "$(GREEN)✓ Example complete! Output: example_output.txt$(NC)"

# Check code format (if clang-format is available)
format:
	@if command -v clang-format > /dev/null; then \
		echo "$(BLUE)Formatting code...$(NC)"; \
		clang-format -i $(SOURCE); \
		echo "$(GREEN)✓ Code formatted$(NC)"; \
	else \
		echo "$(RED)✗ clang-format not found$(NC)"; \
	fi

# Static analysis (if cppcheck is available)
analyze:
	@if command -v cppcheck > /dev/null; then \
		echo "$(BLUE)Running static analysis...$(NC)"; \
		cppcheck --enable=all --std=c++14 $(SOURCE); \
	else \
		echo "$(RED)✗ cppcheck not found$(NC)"; \
	fi

# Memory leak check (requires valgrind)
memcheck: debug
	@if command -v valgrind > /dev/null; then \
		echo "$(BLUE)Running memory leak check...$(NC)"; \
		valgrind --leak-check=full --show-leak-kinds=all ./$(TARGET)_debug --model normal 0 1 --count 1000 --output memcheck.txt; \
	else \
		echo "$(RED)✗ valgrind not found$(NC)"; \
	fi

# Performance profiling (requires gprof)
profile: CXXFLAGS = -std=c++14 -O2 -pg
profile: clean
	@echo "$(BLUE)Building with profiling enabled...$(NC)"
	$(CXX) $(CXXFLAGS) -o $(TARGET)_profile $(SOURCE)
	@echo "Running profiling test..."
	./$(TARGET)_profile --model normal 0 1 --count 1000000 --output profile.txt
	@if command -v gprof > /dev/null; then \
		gprof $(TARGET)_profile gmon.out > profile_report.txt; \
		echo "$(GREEN)✓ Profile report: profile_report.txt$(NC)"; \
	else \
		echo "$(RED)✗ gprof not found$(NC)"; \
	fi

###############################################################################
# Benchmark Targets
###############################################################################

# Quick benchmark
benchmark: release
	@echo "$(BLUE)Running performance benchmark...$(NC)"
	@echo "Testing different data sizes..."
	@time -p ./$(TARGET) --model normal 0 1 --count 1000 --output /dev/null 2>&1 | grep real
	@time -p ./$(TARGET) --model normal 0 1 --count 100000 --output /dev/null 2>&1 | grep real
	@time -p ./$(TARGET) --model normal 0 1 --count 1000000 --output /dev/null 2>&1 | grep real
	@echo "$(GREEN)✓ Benchmark complete$(NC)"

# Comprehensive benchmark (all models)
benchmark-all: release
	@echo "$(BLUE)Benchmarking all statistical models...$(NC)"
	@for model in normal uniform exponential poisson binomial gamma chisquare studentt; do \
		echo "\n$(YELLOW)Testing $$model...$(NC)"; \
		time -p ./$(TARGET) --model $$model 0 1 --count 100000 --output /dev/null 2>&1 | grep real; \
	done
	@echo "$(GREEN)✓ All benchmarks complete$(NC)"

###############################################################################
# Help Target
###############################################################################

help:
	@echo "$(BOLD)Statistical Data Generator - Makefile Help$(NC)"
	@echo ""
	@echo "$(GREEN)Build Targets:$(NC)"
	@echo "  make              - Build standard version"
	@echo "  make debug        - Build debug version with sanitizers"
	@echo "  make release      - Build optimized release version"
	@echo ""
	@echo "$(GREEN)Test Targets:$(NC)"
	@echo "  make test         - Run full test suite"
	@echo "  make quick-test   - Run quick tests (fast)"
	@echo "  make test-all     - Build release and run tests"
	@echo "  make test-verbose - Run tests with verbose output"
	@echo ""
	@echo "$(GREEN)Installation:$(NC)"
	@echo "  make install      - Install to /usr/local/bin (requires sudo)"
	@echo "  make uninstall    - Remove from system (requires sudo)"
	@echo ""
	@echo "$(GREEN)Cleaning:$(NC)"
	@echo "  make clean        - Remove build artifacts"
	@echo "  make distclean    - Deep clean (includes test outputs)"
	@echo ""
	@echo "$(GREEN)Documentation:$(NC)"
	@echo "  make docs         - View main documentation"
	@echo "  make test-docs    - View test documentation"
	@echo ""
	@echo "$(GREEN)Development:$(NC)"
	@echo "  make run-example  - Run with example parameters"
	@echo "  make format       - Format code (requires clang-format)"
	@echo "  make analyze      - Static analysis (requires cppcheck)"
	@echo "  make memcheck     - Memory leak check (requires valgrind)"
	@echo "  make profile      - Performance profiling (requires gprof)"
	@echo ""
	@echo "$(GREEN)Benchmarks:$(NC)"
	@echo "  make benchmark    - Quick performance benchmark"
	@echo "  make benchmark-all- Benchmark all models"
	@echo ""
	@echo "$(GREEN)Other:$(NC)"
	@echo "  make help         - Show this help message"
	@echo ""
	@echo "$(YELLOW)Examples:$(NC)"
	@echo "  make release && make test"
	@echo "  make quick-test"
	@echo "  make install"
	@echo ""
