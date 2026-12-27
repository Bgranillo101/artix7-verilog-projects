IVERILOG ?= iverilog
VVP      ?= vvp
VFLAGS   ?= -Wall
BUILD    := /tmp/artix7_sim

COMMON_FA := common/rtl/full_adder.v
COMMON_PM := common/rtl/debouncer.v common/rtl/bin2bcd.v common/rtl/sevenseg.v
L4_RTL    := $(COMMON_FA) projects/60bit-high-speed-adders/rtl/adder_lib.v
L5_RTL    := projects/8x8-signed-multiplier/rtl/multiplier_controller.v \
             projects/8x8-signed-multiplier/rtl/multiplier_datapath.v \
             projects/8x8-signed-multiplier/rtl/signed_multiplier.v

.PHONY: all test lint clean \
        test-lab1 test-lab2 test-lab3 test-lab4 test-lab5

all: lint test

$(BUILD):
	@mkdir -p $(BUILD)

lint: $(BUILD)
	@echo "=== Linting all RTL + testbenches with $(IVERILOG) $(VFLAGS) ==="
	$(IVERILOG) $(VFLAGS) -o /dev/null projects/combinational-logic/rtl/FourFunctions.v projects/combinational-logic/tb/tb_FourFunctions.v
	$(IVERILOG) $(VFLAGS) -o /dev/null $(COMMON_FA) projects/ripple-adder-subtractor/rtl/rca_4bit.v projects/ripple-adder-subtractor/tb/tb_rca_4bit.v
	$(IVERILOG) $(VFLAGS) -o /dev/null projects/ripple-adder-subtractor/rtl/full_subtractor.v projects/ripple-adder-subtractor/rtl/subtractor_4bit.v projects/ripple-adder-subtractor/tb/tb_subtractor_4bit.v
	$(IVERILOG) $(VFLAGS) -o /dev/null $(COMMON_PM) projects/digital-parking-meter/rtl/*.v projects/digital-parking-meter/tb/tb_top.v
	$(IVERILOG) $(VFLAGS) -o /dev/null $(L4_RTL) projects/60bit-high-speed-adders/rtl/cba.v projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/rtl/vwcsa.v projects/60bit-high-speed-adders/rtl/cba_top60.v projects/60bit-high-speed-adders/rtl/csa_top60.v projects/60bit-high-speed-adders/rtl/vwcsa_top60.v projects/60bit-high-speed-adders/tb/tb_top60.v
	$(IVERILOG) $(VFLAGS) -o /dev/null common/rtl/debouncer.v $(L5_RTL) projects/8x8-signed-multiplier/rtl/multiplier_board_top.v projects/8x8-signed-multiplier/tb/tb_board_top.v
	@echo "PASS: lint clean"

test: test-lab1 test-lab2 test-lab3 test-lab4 test-lab5
	@echo "=========================================="
	@echo " ALL 14 TESTBENCHES PASSED"
	@echo "=========================================="

test-lab1: $(BUILD)
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb_ff.vvp projects/combinational-logic/rtl/FourFunctions.v projects/combinational-logic/tb/tb_FourFunctions.v
	$(VVP) $(BUILD)/tb_ff.vvp

test-lab2: $(BUILD)
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb_rca.vvp $(COMMON_FA) projects/ripple-adder-subtractor/rtl/rca_4bit.v projects/ripple-adder-subtractor/tb/tb_rca_4bit.v
	$(VVP) $(BUILD)/tb_rca.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb_sub.vvp projects/ripple-adder-subtractor/rtl/full_subtractor.v projects/ripple-adder-subtractor/rtl/subtractor_4bit.v projects/ripple-adder-subtractor/tb/tb_subtractor_4bit.v
	$(VVP) $(BUILD)/tb_sub.vvp

test-lab3: $(BUILD)
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb3_ctrl.vvp projects/digital-parking-meter/rtl/cla4.v projects/digital-parking-meter/rtl/datapath.v projects/digital-parking-meter/rtl/controller.v projects/digital-parking-meter/tb/tb_controller.v
	$(VVP) $(BUILD)/tb3_ctrl.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb3_dp.vvp projects/digital-parking-meter/rtl/cla4.v projects/digital-parking-meter/rtl/datapath.v projects/digital-parking-meter/tb/tb_datapath.v
	$(VVP) $(BUILD)/tb3_dp.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb3_in.vvp common/rtl/debouncer.v projects/digital-parking-meter/rtl/input_module.v projects/digital-parking-meter/tb/tb_input.v
	$(VVP) $(BUILD)/tb3_in.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb3_out.vvp common/rtl/bin2bcd.v common/rtl/sevenseg.v projects/digital-parking-meter/tb/tb_output.v
	$(VVP) $(BUILD)/tb3_out.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb3_top.vvp $(COMMON_PM) projects/digital-parking-meter/rtl/*.v projects/digital-parking-meter/tb/tb_top.v
	$(VVP) $(BUILD)/tb3_top.vvp

test-lab4: $(BUILD)
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb4_cba.vvp $(L4_RTL) projects/60bit-high-speed-adders/rtl/cba.v projects/60bit-high-speed-adders/tb/tb_cba.v
	$(VVP) $(BUILD)/tb4_cba.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb4_csa.vvp $(L4_RTL) projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/tb/tb_csa.v
	$(VVP) $(BUILD)/tb4_csa.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb4_vwcsa.vvp $(L4_RTL) projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/rtl/vwcsa.v projects/60bit-high-speed-adders/tb/tb_vwcsa.v
	$(VVP) $(BUILD)/tb4_vwcsa.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb4_top60.vvp $(L4_RTL) projects/60bit-high-speed-adders/rtl/cba.v projects/60bit-high-speed-adders/rtl/csa.v projects/60bit-high-speed-adders/rtl/vwcsa.v projects/60bit-high-speed-adders/rtl/cba_top60.v projects/60bit-high-speed-adders/rtl/csa_top60.v projects/60bit-high-speed-adders/rtl/vwcsa_top60.v projects/60bit-high-speed-adders/tb/tb_top60.v
	$(VVP) $(BUILD)/tb4_top60.vvp

test-lab5: $(BUILD)
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb5_core.vvp $(L5_RTL) projects/8x8-signed-multiplier/tb/tb_signed_multiplier.v
	$(VVP) $(BUILD)/tb5_core.vvp
	$(IVERILOG) $(VFLAGS) -o $(BUILD)/tb5_top.vvp common/rtl/debouncer.v $(L5_RTL) projects/8x8-signed-multiplier/rtl/multiplier_board_top.v projects/8x8-signed-multiplier/tb/tb_board_top.v
	$(VVP) $(BUILD)/tb5_top.vvp

clean:
	rm -rf $(BUILD)
