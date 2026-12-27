# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: D:\Vitis\Vittis_project\FIFO\FIFO_system\_ide\scripts\systemdebugger_fifo_system_1_standalone.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source D:\Vitis\Vittis_project\FIFO\FIFO_system\_ide\scripts\systemdebugger_fifo_system_1_standalone.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -filter {jtag_cable_name =~ "Digilent Arty 210319A277E0A" && level==0 && jtag_device_ctx=="jsn-Arty-210319A277E0A-0362d093-0"}
fpga -file D:/Vitis/Vittis_project/FIFO/FIFO/_ide/bitstream/design_1_wrapper.bit
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
loadhw -hw D:/Vitis/Vittis_project/FIFO/design_1_wrapper/export/design_1_wrapper/hw/design_1_wrapper.xsa -regs
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow D:/Vitis/Vittis_project/FIFO/FIFO/Debug/FIFO.elf
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
con
