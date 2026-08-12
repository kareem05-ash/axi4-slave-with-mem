# Generate working library
vlib work

# Compilation
puts "\n--------------------------------------------------"
puts "------------ Compilation Started... --------------"
puts "--------------------------------------------------\n"

set filesToBeCompiled {../../../include/mem_pkg.sv ../../../dut/axi_memory.v axi_mem_tb.sv}

vlog {*}$filesToBeCompiled

puts "\n--------- Compilation Done Successfully ----------"

foreach file $filesToBeCompiled {
    puts " > $file"
}
puts ""

puts "\n--------------------------------------------------"
puts "------------- Simulation Started... --------------"
puts "--------------------------------------------------\n"

# Simulation
vsim -c work.axi_mem_tb
# vsim -voptargs=+acc work.axi_mem_tb
# add wave *
# add wave -position insertpoint \
# sim:/queues/name

run -all

quit -f