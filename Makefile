IVERILOG  ?= iverilog
VVP       ?= vvp
VERILATOR ?= verilator
VFLAGS    ?= -Wall -g2005
BUILD     ?= build/sim

COMMON_FA := common/rtl/full_adder.v
COMMON_PM := common/rtl/debouncer.v common/rtl/bin2bcd.v common/rtl/sevenseg.v

L1_RTL := projects/combinational-logic/rtl/FourFunctions.v
L2_RCA := $(COMMON_FA) projects/ripple-adder-subtractor/rtl/rca_4bit.v
L2_SUB := projects/ripple-adder-subtractor/rtl/full_subtractor.v projects/ripple-adder-subtractor/rtl/subtractor_4bit.v
L3_RTL := $(COMMON_PM) \
          projects/digital-parking-meter/rtl/cla4.v \
          projects/digital-parking-meter/rtl/controller.v \
          projects/digital-parking-meter/rtl/datapath.v \
          projects/digital-parking-meter/rtl/input_module.v \
          projects/digital-parking-meter/rtl/parking_meter_top.v
L4_LIB := $(COMMON_FA) projects/60bit-high-speed-adders/rtl/adder_lib.v
L4_RTL := $(L4_LIB) \
          projects/60bit-high-speed-adders/rtl/cba.v \
          projects/60bit-high-speed-adders/rtl/csa.v \
          projects/60bit-high-speed-adders/rtl/vwcsa.v \
          projects/60bit-high-speed-adders/rtl/cba_top60.v \
          projects/60bit-high-speed-adders/rtl/csa_top60.v \
          projects/60bit-high-speed-adders/rtl/vwcsa_top60.v \
          projects/60bit-high-speed-adders/rtl/behavioral_top60.v
L5_CORE := projects/8x8-signed-multiplier/rtl/multiplier_controller.v \
           projects/8x8-signed-multiplier/rtl/multiplier_datapath.v \
           projects/8x8-signed-multiplier/rtl/signed_multiplier.v
L5_TOP  := common/rtl/debouncer.v $(L5_CORE) projects/8x8-signed-multiplier/rtl/multiplier_board_top.v

.PHONY: all test lint lint-verilator clean \
        test-combinational test-adder-subtractor test-parking-meter test-adders60 test-multiplier \
        test-lab1 test-lab2 test-lab3 test-lab4 test-lab5

all: lint test

$(BUILD):
	@mkdir -p $(BUILD)

lint: $(BUILD)
	@echo "=== Linting all RTL and all 15 testbenches ($(IVERILOG) $(VFLAGS)) ==="
	$(IVERILOG) $(VFLAGS) -s tb_FourFunctions -o /dev/null $(L1_RTL) projects/combinational-logic/tb/tb_FourFunctions.v
	$(IVERILOG) $(VFLAGS) -s tb_rca_4bit -o /dev/null $(L2_RCA) projects/ripple-adder-subtractor/tb/tb_rca_4bit.v
	$(IVERILOG) $(VFLAGS) -s tb_subtractor_4bit -o /dev/null $(L2_SUB) projects/ripple-adder-subtractor/tb/tb_subtractor_4bit.v
	$(IVERILOG) $(VFLAGS) -s tb_controller -o /dev/null projects/digital-parking-meter/rtl/cla4.v projects/digital-parking-meter/rtl/datapath.v projects/digital-parking-meter/rtl/controller.v projects/digital-parking-meter/tb/tb_controller.v
	$(IVERILOG) $(VFLAGS) -s tb_datapath -o /dev/null projects/digital-parking-meter/rtl/cla4.v projects/digital-parking-meter/rtl/datapath.v projects/digital-parking-meter/tb/tb_datapath.v
	$(IVERILOG) $(VFLAGS) -s tb_input -o /dev/null common/rtl/debouncer.v projects/digital-parking-meter/rtl/input_module.v projects/digital-parking-meter/tb/tb_input.v
	$(IVERILOG) $(VFLAGS) -s tb_output -o /dev/null common/rtl/bin2bcd.v common/rtl/sevenseg.v projects/digital-parking-meter/tb/tb_output.v
	$(IVERILOG) $(VFLAGS) -s tb_top -o /dev/null $(L3_RTL) projects/digital-parking-meter/tb/tb_top.v
	$(IVERILOG) $(VFLAGS) -s tb_cba -o /dev/null $(L4_LIB) projects/60bit-high-speed-adders/rtl/cba.v projects/60bit-high-speed-adders/tb/tb_cba.v
	$(IVERILOG) $(VFLAGS) -s tb_csa -o /dev/null $(L4_LIB) projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/tb/tb_csa.v
	$(IVERILOG) $(VFLAGS) -s tb_vwcsa -o /dev/null $(L4_LIB) projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/rtl/vwcsa.v projects/60bit-high-speed-adders/tb/tb_vwcsa.v
	$(IVERILOG) $(VFLAGS) -s tb_top60 -o /dev/null $(L4_RTL) projects/60bit-high-speed-adders/tb/tb_top60.v
	$(IVERILOG) $(VFLAGS) -s tb_cba8_board -o /dev/null $(L4_LIB) projects/60bit-high-speed-adders/rtl/cba.v projects/60bit-high-speed-adders/rtl/cba8_board.v projects/60bit-high-speed-adders/tb/tb_cba8_board.v
	$(IVERILOG) $(VFLAGS) -s tb_signed_multiplier -o /dev/null $(L5_CORE) projects/8x8-signed-multiplier/tb/tb_signed_multiplier.v
	$(IVERILOG) $(VFLAGS) -s tb_board_top -o /dev/null $(L5_TOP) projects/8x8-signed-multiplier/tb/tb_board_top.v
	@echo "PASS: iverilog lint clean"

lint-verilator:
	@command -v $(VERILATOR) >/dev/null 2>&1 || { echo "verilator not installed; skipping"; exit 0; }
	$(VERILATOR) --lint-only -Wall --top-module FourFunctions $(L1_RTL)
	$(VERILATOR) --lint-only -Wall --top-module rca_4bit $(L2_RCA)
	$(VERILATOR) --lint-only -Wall --top-module subtractor_4bit $(L2_SUB)
	$(VERILATOR) --lint-only -Wall --top-module parking_meter_top $(L3_RTL)
	$(VERILATOR) --lint-only -Wall --top-module vwcsa_top60 $(L4_RTL)
	$(VERILATOR) --lint-only -Wall --top-module multiplier_board_top $(L5_TOP)
	@echo "PASS: verilator lint clean"

test: test-combinational test-adder-subtractor test-parking-meter test-adders60 test-multiplier
	@echo "=========================================="
	@echo " ALL 15 TESTBENCHES PASSED"
	@echo "=========================================="

test-combinational: $(BUILD)
	$(IVERILOG) $(VFLAGS) -s tb_FourFunctions -o $(BUILD)/tb_ff.vvp $(L1_RTL) projects/combinational-logic/tb/tb_FourFunctions.v
	$(VVP) $(BUILD)/tb_ff.vvp

test-adder-subtractor: $(BUILD)
	$(IVERILOG) $(VFLAGS) -s tb_rca_4bit -o $(BUILD)/tb_rca.vvp $(L2_RCA) projects/ripple-adder-subtractor/tb/tb_rca_4bit.v
	$(VVP) $(BUILD)/tb_rca.vvp
	$(IVERILOG) $(VFLAGS) -s tb_subtractor_4bit -o $(BUILD)/tb_sub.vvp $(L2_SUB) projects/ripple-adder-subtractor/tb/tb_subtractor_4bit.v
	$(VVP) $(BUILD)/tb_sub.vvp

test-parking-meter: $(BUILD)
	$(IVERILOG) $(VFLAGS) -s tb_controller -o $(BUILD)/tb3_ctrl.vvp projects/digital-parking-meter/rtl/cla4.v projects/digital-parking-meter/rtl/datapath.v projects/digital-parking-meter/rtl/controller.v projects/digital-parking-meter/tb/tb_controller.v
	$(VVP) $(BUILD)/tb3_ctrl.vvp
	$(IVERILOG) $(VFLAGS) -s tb_datapath -o $(BUILD)/tb3_dp.vvp projects/digital-parking-meter/rtl/cla4.v projects/digital-parking-meter/rtl/datapath.v projects/digital-parking-meter/tb/tb_datapath.v
	$(VVP) $(BUILD)/tb3_dp.vvp
	$(IVERILOG) $(VFLAGS) -s tb_input -o $(BUILD)/tb3_in.vvp common/rtl/debouncer.v projects/digital-parking-meter/rtl/input_module.v projects/digital-parking-meter/tb/tb_input.v
	$(VVP) $(BUILD)/tb3_in.vvp
	$(IVERILOG) $(VFLAGS) -s tb_output -o $(BUILD)/tb3_out.vvp common/rtl/bin2bcd.v common/rtl/sevenseg.v projects/digital-parking-meter/tb/tb_output.v
	$(VVP) $(BUILD)/tb3_out.vvp
	$(IVERILOG) $(VFLAGS) -s tb_top -o $(BUILD)/tb3_top.vvp $(L3_RTL) projects/digital-parking-meter/tb/tb_top.v
	$(VVP) $(BUILD)/tb3_top.vvp

test-adders60: $(BUILD)
	$(IVERILOG) $(VFLAGS) -s tb_cba -o $(BUILD)/tb4_cba.vvp $(L4_LIB) projects/60bit-high-speed-adders/rtl/cba.v projects/60bit-high-speed-adders/tb/tb_cba.v
	$(VVP) $(BUILD)/tb4_cba.vvp
	$(IVERILOG) $(VFLAGS) -s tb_csa -o $(BUILD)/tb4_csa.vvp $(L4_LIB) projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/tb/tb_csa.v
	$(VVP) $(BUILD)/tb4_csa.vvp
	$(IVERILOG) $(VFLAGS) -s tb_vwcsa -o $(BUILD)/tb4_vwcsa.vvp $(L4_LIB) projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/rtl/vwcsa.v projects/60bit-high-speed-adders/tb/tb_vwcsa.v
	$(VVP) $(BUILD)/tb4_vwcsa.vvp
	$(IVERILOG) $(VFLAGS) -s tb_top60 -o $(BUILD)/tb4_top60.vvp $(L4_RTL) projects/60bit-high-speed-adders/tb/tb_top60.v
	$(VVP) $(BUILD)/tb4_top60.vvp
	$(IVERILOG) $(VFLAGS) -s tb_cba8_board -o $(BUILD)/tb4_cba8.vvp $(L4_LIB) projects/60bit-high-speed-adders/rtl/cba.v projects/60bit-high-speed-adders/rtl/cba8_board.v projects/60bit-high-speed-adders/tb/tb_cba8_board.v
	$(VVP) $(BUILD)/tb4_cba8.vvp

test-multiplier: $(BUILD)
	$(IVERILOG) $(VFLAGS) -s tb_signed_multiplier -o $(BUILD)/tb5_core.vvp $(L5_CORE) projects/8x8-signed-multiplier/tb/tb_signed_multiplier.v
	$(VVP) $(BUILD)/tb5_core.vvp
	$(IVERILOG) $(VFLAGS) -s tb_board_top -o $(BUILD)/tb5_top.vvp $(L5_TOP) projects/8x8-signed-multiplier/tb/tb_board_top.v
	$(VVP) $(BUILD)/tb5_top.vvp

test-lab1: test-combinational
test-lab2: test-adder-subtractor
test-lab3: test-parking-meter
test-lab4: test-adders60
test-lab5: test-multiplier

clean:
	rm -rf $(BUILD)
