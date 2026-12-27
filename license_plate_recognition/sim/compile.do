vlib work
vmap work work
vlog  -work work glbl.v

#library
#vlog  -work work ../../library/artix7/*.v

#IP
#vlog  -work work ../../../source_code/ROM_IP/rom_controller.v

#SourceCode
proc collect_rtl {dir} {
    set files {}
    foreach f [glob -nocomplain -directory $dir *.v *.sv] {
        lappend files $f
    }
    foreach d [glob -nocomplain -directory $dir -types d *] {
        set files [concat $files [collect_rtl $d]]
    }
    return $files
}
set rtl_files [collect_rtl ../src]
eval vlog -sv -work work $rtl_files

#Testbench
vlog  -work work bmp_sim_VIP_rbg2YCbcr_projection_tb.v

#Load design (keep registers/nets readable for hierarchical access without wave overhead)
vsim -voptargs=+acc=r work.glbl work.bmp_sim_VIP_rbg2YCbcr_projection_tb

#Clear previous result file and capture char_index whenever match_valid pulses high
set res_fp [open "char_index_result.txt" "w"]
close $res_fp

when -label log_char_index {sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_plate_recognition/match_valid == 1'b1} {
    #set val [examine -radix unsigned sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_plate_recognition/char_index]
    set val [list]
    for {set idx 0} {$idx < 8} {incr idx} {
        lappend val [examine -radix unsigned "sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_plate_recognition/char_index($idx)"]
    }	
    set msg "time=$now  char_index = $val"
    echo $msg
    set fp [open "char_index_result.txt" "a"]
    puts $fp $msg
    close $fp
}

#Add signal into wave window
#do wave.do
add wave -radix unsigned sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_plate_recognition/match_valid
add wave -radix unsigned sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_plate_recognition/char_index

radix define plate_province {
    8'd0  "Jing",
    8'd1  "E",
    8'd2  "Wan",
    8'd3  "Hu",
    8'd4  "Su",
    8'd5  "Meng",
    8'd6  "Xiang",
    8'd7  "Zhe",
    8'd8  "Lu",
    8'd9  "Yue",
    8'd10 "Yu",
    8'd11 "Yun",
    -default unsigned
}

radix define plate_alnum {
    8'd0  "A", 8'd1  "B", 8'd2  "C", 8'd3  "D", 8'd4  "E",
    8'd5  "F", 8'd6  "G", 8'd7  "H", 8'd8  "J", 8'd9  "K",
    8'd10 "L", 8'd11 "M", 8'd12 "N", 8'd13 "P", 8'd14 "Q",
    8'd15 "R", 8'd16 "S", 8'd17 "T", 8'd18 "U", 8'd19 "V",
    8'd20 "W", 8'd21 "X", 8'd22 "Y", 8'd23 "Z",
    8'd24 "0", 8'd25 "1", 8'd26 "2", 8'd27 "3", 8'd28 "4",
    8'd29 "5", 8'd30 "6", 8'd31 "7", 8'd32 "8", 8'd33 "9",
    -default unsigned
}

add wave -divider "Plate Decoded"
catch {add wave -radix plate_province "sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_plate_recognition/char_index(0)"}
for {set idx 1} {$idx < 8} {incr idx} {
    catch {add wave -radix plate_alnum "sim:/bmp_sim_VIP_rbg2YCbcr_projection_tb/u_plate_recognition/char_index($idx)"}
}


run 53 ms

#Print captured summary again at the very end so it is never scrolled away
echo "========== char_index_result.txt =========="
if {[file exists "char_index_result.txt"]} {
    set fp [open "char_index_result.txt" "r"]
    echo [read $fp]
    close $fp
}
echo "==========================================="
