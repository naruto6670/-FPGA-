transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/game_logic.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/score_bcd.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/m1.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/m2000.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/m100.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/key_debounce.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/m40.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/lx.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/you.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/xi.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/jie.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/shu1.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/yang.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/shu2.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/jiang.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/lcd_driver.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork/db {E:/quartus work/bigwork/db/m1_altpll.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/gai7447.v}
vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/lcd_display.v}

vlog -vlog01compat -work work +incdir+E:/quartus\ work/bigwork {E:/quartus work/bigwork/tb_game_logic.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneive_ver -L rtl_work -L work -voptargs="+acc"  tb_game_logical

add wave *
view structure
view signals
run -all
