# Cadence Modus DFT 20.12 - stuck-at ATPG for the gate-level BCD adder
#
#   cd modus
#   modus -file run_atpg.tcl
#
# Reads ../rtl/bcd_adder.v, builds a FULLSCAN test mode (the design is purely
# combinational, so there are no scan chains), and runs six ATPG experiments
# with different pattern / coverage limits. Fault statistics go to
# testresults/logs, the hard-fault list to faults_hard_FULL.log, and the FULL
# pattern set is exported as Verilog and STIL to exports/.

build_model -designsource ../rtl/bcd_adder.v
build_testmode -testmode FULLSCAN
verify_test_structures -testmode FULLSCAN
build_faultmodel

# FULL: no limit (maximum coverage)
create_logic_tests -testmode FULLSCAN -experiment FULL -append no
report_fault_statistics -testmode FULLSCAN -experiment FULL

# HS: 1 pattern
create_logic_tests -testmode FULLSCAN -experiment HS -append no -maxpatterns 1
report_fault_statistics -testmode FULLSCAN -experiment HS

# GP: 3 patterns
create_logic_tests -testmode FULLSCAN -experiment GP -append no -maxpatterns 3
report_fault_statistics -testmode FULLSCAN -experiment GP

# MP: 5 patterns
create_logic_tests -testmode FULLSCAN -experiment MP -append no -maxpatterns 5
report_fault_statistics -testmode FULLSCAN -experiment MP

# reduced_faults: 2 patterns
create_logic_tests -testmode FULLSCAN -experiment reduced_faults -append no -maxpatterns 2
report_fault_statistics -testmode FULLSCAN -experiment reduced_faults

# C70: stop at 70 % coverage
create_logic_tests -testmode FULLSCAN -experiment C70 -append no -maxcoverage 70.0
report_fault_statistics -testmode FULLSCAN -experiment C70

# Untested / aborted / redundant faults of the FULL run
report_faults -testmode FULLSCAN -experiment FULL -experimentonly yes -faulttype static \
    -faultstatus untested,aborted,redundant -logfile faults_hard_FULL.log

# Export the FULL pattern set
file mkdir exports/verilog exports/stil
write_vectors -testmode FULLSCAN -inexperiment FULL -language verilog -exportdir [file normalize exports/verilog]
write_vectors -testmode FULLSCAN -inexperiment FULL -language stil    -exportdir [file normalize exports/stil]

exit
