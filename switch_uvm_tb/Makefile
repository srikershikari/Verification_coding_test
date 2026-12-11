# Makefile for UVM Testbench - switch (VCS or QuestaSim)
# SIMULATOR = VCS    : Synopsys VCS + Verdi
# SIMULATOR = Questa : Mentor/Siemens QuestaSim
# Keep this file in the same folder as the .sv files

SIMULATOR = VCS

FSDB_PATH = /home/cad/eda/SYNOPSYS/VERDI_2022/verdi/T-2022.06-SP1/share/PLI/VCS/LINUX64

RTL  = switch.sv
INC  = +incdir+.
SVTB = switch_if.sv switch_pkg.sv tb_top.sv
COV  = -cm line+cond+fsm+tgl+branch+assert

.PHONY: help clean sv_cmp run_test run_test1 run_test2 view_wave1 view_wave2 view_wave3 regress report cov

help:
	@echo "============================================================"
	@echo " make clean      : remove logs and intermediate files"
	@echo " make sv_cmp     : compile the code"
	@echo " make run_test   : positive test"
	@echo " make run_test1  : negative test"
	@echo " make run_test2  : corner test"
	@echo " make view_wave1 : waveform of positive test"
	@echo " make view_wave2 : waveform of negative test"
	@echo " make view_wave3 : waveform of corner test"
	@echo " make regress    : clean, compile, run all, merge coverage"
	@echo " make report     : merge coverage of all three tests"
	@echo " make cov        : open merged coverage report"
	@echo "============================================================"

clean: clean_$(SIMULATOR)
sv_cmp: sv_cmp_$(SIMULATOR)
run_test: run_test_$(SIMULATOR)
run_test1: run_test1_$(SIMULATOR)
run_test2: run_test2_$(SIMULATOR)
view_wave1: view_wave1_$(SIMULATOR)
view_wave2: view_wave2_$(SIMULATOR)
view_wave3: view_wave3_$(SIMULATOR)
regress: regress_$(SIMULATOR)
report: report_$(SIMULATOR)
cov: cov_$(SIMULATOR)

# ------------------------- QuestaSim targets -------------------------
VSIMOPT = -voptargs=+acc
VSIMCOV = -coverage -assertdebug -cvgperinstance
VCOVOPT = -cvg -details -nocompactcrossbins -codeAll -assert -directive -html

# $(call vsim_run,<number>,<testname>)
define vsim_run
	vsim -c $(VSIMOPT) $(VSIMCOV) -sv_seed random -wlf wave_file$(1).wlf \
	    -l test$(1).log work.tb_top +UVM_TESTNAME=$(2) \
	    -do "log -r /*; coverage save -onexit mem_cov$(1); run -all; exit"
	vcover report $(VCOVOPT) mem_cov$(1)
endef

sv_cmp_Questa:
	vlib work
	vmap work work
	vlog -work work -timescale 1ns/1ns +cover=bcesft $(INC) $(RTL) $(SVTB)
	touch .questa_compiled

# Compile automatically if not compiled or a source file changed
.questa_compiled: $(wildcard *.sv)
	$(MAKE) sv_cmp_Questa

run_test_Questa: .questa_compiled
	$(call vsim_run,1,switch_positive_test)

run_test1_Questa: .questa_compiled
	$(call vsim_run,2,switch_negative_test)

run_test2_Questa: .questa_compiled
	$(call vsim_run,3,switch_corner_test)

view_wave1_Questa:
	vsim -view wave_file1.wlf

view_wave2_Questa:
	vsim -view wave_file2.wlf

view_wave3_Questa:
	vsim -view wave_file3.wlf

report_Questa:
	vcover merge mem_cov mem_cov1 mem_cov2 mem_cov3
	vcover report $(VCOVOPT) mem_cov

regress_Questa:
	$(MAKE) clean_Questa
	$(MAKE) sv_cmp_Questa
	$(MAKE) run_test_Questa
	$(MAKE) run_test1_Questa
	$(MAKE) run_test2_Questa
	$(MAKE) report_Questa
	@grep -hE ": (PASSED|FAILED)" test1.log test2.log test3.log

cov_Questa:
	firefox covhtmlreport/index.html &

clean_Questa:
	rm -rf transcript* *.log covhtml* mem_cov* *.wlf modelsim.ini work .questa_compiled

# ---------------------------- VCS targets ----------------------------
sv_cmp_VCS:
	vcs -l vcs.log -timescale=1ns/1ns -sverilog -ntb_opts uvm -full64 \
	    -debug_access+all -kdb -lca -assert svaext $(COV) \
	    +define+DUMP_FSDB -P $(FSDB_PATH)/novas.tab $(FSDB_PATH)/pli.a \
	    $(INC) $(RTL) $(SVTB)

# Compile automatically if simv is missing or a source file changed
simv: $(wildcard *.sv)
	$(MAKE) sv_cmp

run_test_VCS: simv
	./simv -l test1.log $(COV) -cm_dir ./mem_cov1 +fsdbfile+wave1.fsdb \
	    +ntb_random_seed_automatic +UVM_TESTNAME=switch_positive_test
	urg -dir mem_cov1.vdb -format both -report urgReport1

run_test1_VCS: simv
	./simv -l test2.log $(COV) -cm_dir ./mem_cov2 +fsdbfile+wave2.fsdb \
	    +ntb_random_seed_automatic +UVM_TESTNAME=switch_negative_test
	urg -dir mem_cov2.vdb -format both -report urgReport2

run_test2_VCS: simv
	./simv -l test3.log $(COV) -cm_dir ./mem_cov3 +fsdbfile+wave3.fsdb \
	    +ntb_random_seed_automatic +UVM_TESTNAME=switch_corner_test
	urg -dir mem_cov3.vdb -format both -report urgReport3

view_wave1_VCS:
	verdi -ssf wave1.fsdb

view_wave2_VCS:
	verdi -ssf wave2.fsdb

view_wave3_VCS:
	verdi -ssf wave3.fsdb

report_VCS:
	urg -dir mem_cov1.vdb mem_cov2.vdb mem_cov3.vdb \
	    -dbname merged_dir/merged_test -format both -report urgReport

# Sub-makes keep the order correct even with make -j
regress_VCS:
	$(MAKE) clean
	$(MAKE) sv_cmp
	$(MAKE) run_test
	$(MAKE) run_test1
	$(MAKE) run_test2
	$(MAKE) report
	@grep -hE ": (PASSED|FAILED)" test1.log test2.log test3.log

cov_VCS:
	firefox urgReport/dashboard.html &

clean_VCS:
	rm -rf simv* csrc* *.tmp *.vpd *.vdb *.key *.log *hdrs.h \
	       urgReport* merged_dir *.fsdb novas* verdi*