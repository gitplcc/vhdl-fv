GHDL          = ghdl
GTKWAVE       = gtkwave
TOP           = contador_tb
WORKDIR       = work

OSVVM_LIB_DIR ?= /opt/vhdl_libs/osvvm
UVVM_LIB_DIR  ?= /opt/vhdl_libs/uvvm

# Automatically discover all VHDL and PSL source files
VHDL_SRCS     = $(wildcard rtl/*.vhd tb/*.vhd)
PSL_SRCS      = $(wildcard rtl/*.psl tb/*.psl psl/*.psl)
ALL_SRCS      = $(VHDL_SRCS) $(PSL_SRCS)

# GHDL library database & waveform output paths
WORK_DB       = $(WORKDIR)/work-obj08.cf
WAVE_FILE     = $(WORKDIR)/$(TOP).ghw
GTKW_SAVE     = $(wildcard $(TOP).gtkw tb/$(TOP).gtkw)

GHDLFLAGS     = --std=08 \
                -frelaxed \
                -fpsl \
                --workdir=$(WORKDIR) \
                --warn-no-hide \
                --warn-no-shared

GHDLLIBS      = -P$(UVVM_LIB_DIR)/uvvm_util \
                -P$(OSVVM_LIB_DIR)

# Simulation flags: dump GHW waveform and stop on PSL/VHDL errors
GHDLRUNFLAGS ?= --assert-level=error \
                --wave=$(WAVE_FILE) \
                --psl-report=$(WORKDIR)/psl-report.json \
				--assert-level=failure

.PHONY: all check-env import run wave view clean

all: $(WORKDIR)/$(TOP)

check-env:
	@echo "=== Herramientas oss-cad-suite ==="
	@ghdl --version | head -n 2
	@yosys -V
	@sby --version || true
	@z3 --version
	@echo "=== Librerías VHDL precompiladas ==="
	@ls -la $(OSVVM_LIB_DIR)
	@ls -la $(UVVM_LIB_DIR)

# 1. Import all sources into the GHDL library database
import: $(WORK_DB)

$(WORK_DB): $(ALL_SRCS) | $(WORKDIR)
	$(GHDL) -i $(GHDLFLAGS) $(GHDLLIBS) $(ALL_SRCS)

# 2. Build (analyze + elaborate) the top-level entity
$(WORKDIR)/$(TOP): $(WORK_DB) $(ALL_SRCS)
	$(GHDL) -a $(GHDLFLAGS) $(GHDLLIBS) rtl/contador_load_rst.vhd psl/contador_psl.psl
	$(GHDL) -m $(GHDLFLAGS) $(GHDLLIBS) -o $@ $(TOP)

# 3. Run simulation and generate the .ghw file (file target tracks dependencies)
$(WAVE_FILE): $(WORKDIR)/$(TOP)
	./$(WORKDIR)/$(TOP) $(GHDLRUNFLAGS)

run: $(WAVE_FILE)

# 4. Run simulation (if needed) and open GTKWave
wave: $(WAVE_FILE)
	$(GTKWAVE) $(WAVE_FILE) $(GTKW_SAVE) &

# Open GTKWave immediately without re-running simulation
view:
	$(GTKWAVE) $(WAVE_FILE) $(GTKW_SAVE) &

$(WORKDIR):
	mkdir -p $@

clean:
	rm -rf $(WORKDIR)
