v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 2840 -630 2920 -630 { lab=out}
N 2580 -650 2680 -650 { lab=vctrl}
N 2420 -740 2420 -650 { lab=vdd}
N 2500 -820 2760 -820 { lab=vdd}
N 2500 -440 2760 -440 { lab=GND}
N 2420 -820 2500 -820 { lab=vdd}
N 2420 -440 2500 -440 { lab=GND}
N 2580 -680 2580 -650 { lab=vctrl}
N 2920 -670 2920 -630 { lab=out}
N 2760 -720 2760 -680 { lab=net1}
N 2760 -820 2760 -780 { lab=vdd}
N 2420 -820 2420 -740 { lab=vdd}
N 2760 -480 2760 -440 { lab=GND}
N 2760 -580 2760 -540 { lab=net2}
N 2420 -590 2420 -440 { lab=GND}
N 3000 -620 3050 -620 { lab=out}
N 3350 -600 3400 -600 { lab=GND}
N 3350 -620 3400 -620 { lab=vdd}
N 3030 -690 3060 -690 { lab=out}
N 3140 -690 3180 -690 { lab=buf1_out}
N 3630 -690 3680 -690 { lab=buf16_out}
N 3500 -690 3550 -690 { lab=#net3}
N 3260 -690 3300 -690 { lab=#net4}
N 3380 -690 3420 -690 { lab=#net5}
N 2570 -460 2570 -440 { lab=GND}
N 2540 -500 2540 -440 { lab=GND}
N 2510 -540 2510 -440 { lab=GND}
N 2480 -580 2480 -440 { lab=GND}
N 2480 -640 2680 -640 { lab=vsel0}
N 2510 -630 2680 -630 { lab=vsel1}
N 2510 -630 2510 -600 { lab=vsel1}
N 2540 -620 2540 -560 { lab=vsel2}
N 2540 -620 2680 -620 { lab=vsel2}
N 2570 -610 2680 -610 { lab=vsel3}
N 2570 -610 2570 -520 { lab=vsel3}
C {3-stage_cs-vco_dp9.sym} 2760 -630 0 0 {name=x1}
C {vsource.sym} 2420 -620 0 0 {name=V2 value=vdd_par}
C {lab_wire.sym} 2640 -820 0 0 {name=l1 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 2650 -440 0 0 {name=l2 sig_type=std_logic lab=GND}
C {gnd.sym} 2680 -440 0 0 {name=l3 lab=GND}
C {lab_wire.sym} 2650 -650 0 0 {name=l4 sig_type=std_logic lab=vctrl}
C {lab_wire.sym} 2910 -630 0 0 {name=l5 sig_type=std_logic lab=out}
C {code_shown.sym} 2910 -850 0 0 {name=s1 only_toplevel=false value="
.lib /foss/pdks/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.param MC_PR_SWITCH=0
.temp 27
.param vdd_par = 1.8
.include /foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"}
C {code_shown.sym} 2890 -530 0 0 {name=s2 only_toplevel=false value="*V1 vctrl GND 0.9
*V1 vctrl GND pwl(0, 0, 1n, 0, 1.1n, 0.9, 2n, 0.9, 2.1n, \{vcontrol_par\})


V1 vctrl GND dc \{vcontrol_par\}

* Per-stage calibrated MOSFET thermal + 1/f noise currents on the 3 ring nodes
Inoise1 x1.net3 GND dc 0 trnoise(1.8u 5p 1 0.15u)
Inoise2 x1.net4 GND dc 0 trnoise(1.8u 5p 1 0.15u)
Inoise3 x1.net5 GND dc 0 trnoise(1.8u 5p 1 0.15u)


.save v(vctrl) v(out) v(buf16_out) i(vmeas_current_vdd) i(vmeas_current_gnd)
+ @m.x1.xm26.msky130_fd_pr__nfet_01v8[id]
+ @m.x1.xm16a.msky130_fd_pr__nfet_01v8[id]
+ @m.x1.xm16b.msky130_fd_pr__nfet_01v8[id]
+ @m.x1.xm16c.msky130_fd_pr__nfet_01v8[id]
+ @m.x1.xm16d.msky130_fd_pr__nfet_01v8[id]
+ @m.x1.xm11a.msky130_fd_pr__pfet_01v8[id]

.options method=gear reltol=1e-4 abstol=1e-12 vntol=1e-6

.param vcontrol_par = 0.9
.param paracap = 2.93f

* VCO current mirror select controls:
.param p_sel0 = 1.8
.param p_sel1 = 0
.param p_sel2 = 0
.param p_sel3 = 0

* Legacy DP6 parameters (kept for compatibility with other sweep blocks):
.param W_delay_pmos = 0.5
.param W_delay_nmos = 0.36
.param M5_and_M6_multiple = 4
.param L_of_mirrors = 0.18
.param W_of_mirrors = 2.4
.param W_of_input_mirror = 1
.param W_m5 = 0.5
.param W_m6 = 0.36

.param t_start_par = 0
.param t_step_par = 10p
.param t_stop_par = 100n


.control
  alterparam p_sel0 = 1.8
  alterparam p_sel1 = 0
  alterparam p_sel2 = 0
  alterparam p_sel3 = 0
  alterparam vcontrol_par = 0.9
  reset
  * 300 ns at 1p maxstep -> ~1,000 cycles at 3.6 GHz
  tran 1p 300n 20n 1p
  wrdata vco_trnoise.txt v(out)
.endc



*THESE WORK:
*.meas tran Tvco_OUTSIDE_WHILE TRIG v(out) VAL=0.5*1.8 RISE=50 TARG v(out) VAL=0.5*1.8 RISE=51
*.meas tran Tvco_OUTSIDE_WHILE TRIG v(out) VAL=0.5*1.8 RISE=4 TARG v(out) VAL=0.5*1.8 RISE=5
*.meas tran fvco_OUTSIDE_WHILE PARAM='1/Tvco_OUTSIDE_WHILE'
*.meas tran Supply_current_rms_OUTSIDE_WHILE RMS i(vmeas_current_vdd) FROM=10e-9 TO=40e-9
*.meas tran Ground_current_rms_OUTSIDE_WHILE RMS i(vmeas_current_gnd) FROM=10e-9 TO=40e-9
*.meas tran vctrl_avg_OUTSIDE_WHILE AVG v(vctrl) FROM=10e-9 TO=20e-9
*.meas tran vhigh_OUTSIDE_WHILE MAX v(out) FROM=10e-9 TO=20e-9
*.meas tran vlow_OUTSIDE_WHILE MIN v(out) FROM=10e-9 TO=20e-9
*.meas tran peak_to_peak_OUTSIDE_WHILE PARAM='vhigh_OUTSIDE_WHILE-vlow_OUTSIDE_WHILE'

*.meas tran supply_current_rms RMS i(vmeas_current_vdd) FROM='t_start_par' TO='t_stop_par'

*IF NORMAL circuit: (couldn't wrap this inside an if)
  *.meas tran m26_current_rms RMS @m.x1.xm26.msky130_fd_pr__nfet_01v8[id] FROM='t_stop_par/2' TO='t_stop_par'
  *.meas tran m7_current_rms RMS @m.x1.xm7.msky130_fd_pr__nfet_01v8[id] FROM='t_stop_par/2' TO='t_stop_par'
*IF LVT circuit: (couldn't wrap this inside an if)
  *.meas tran m26_lvt_current_rms RMS @m.x1.xm26.msky130_fd_pr__nfet_01v8_lvt[id] FROM='t_stop_par/2' TO='t_stop_par'
  *.meas tran m7_lvt_current_rms RMS @m.x1.xm7.msky130_fd_pr__nfet_01v8_lvt[id] FROM='t_stop_par/2' TO='t_stop_par'



"}
C {iopin.sym} 2560 -680 0 0 {name=p1 lab=vctrl}
C {iopin.sym} 2920 -670 0 0 {name=p2 lab=out}
C {vsource.sym} 2760 -750 0 0 {name=Vmeas_current_vdd value=0}
C {vsource.sym} 2760 -510 0 0 {name=Vmeas_current_gnd value=0}
C {fdiv2_loadmodel.sym} 3200 -610 0 0 {name=x2}
C {lab_wire.sym} 3390 -620 0 0 {name=l6 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 3390 -600 0 0 {name=l7 sig_type=std_logic lab=GND}
C {lab_wire.sym} 3030 -620 0 0 {name=l9 sig_type=std_logic lab=out}
C {sky130_stdcells/clkbuf_1.sym} 3100 -690 0 0 {name=x3 VGND=GND VNB=GND VPB=vdd VPWR=vdd prefix=sky130_fd_sc_hd__ }
C {lab_wire.sym} 3050 -690 0 0 {name=l8 sig_type=std_logic lab=out}
C {lab_wire.sym} 3170 -690 0 0 {name=l10 sig_type=std_logic lab=buf1_out}
C {sky130_stdcells/clkbuf_2.sym} 3220 -690 0 0 {name=x4 VGND=GND VNB=GND VPB=vdd VPWR=vdd prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/clkbuf_4.sym} 3340 -690 0 0 {name=x5 VGND=GND VNB=GND VPB=vdd VPWR=vdd prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/clkbuf_8.sym} 3460 -690 0 0 {name=x6 VGND=GND VNB=GND VPB=vdd VPWR=vdd prefix=sky130_fd_sc_hd__ }
C {sky130_stdcells/clkbuf_16.sym} 3590 -690 0 0 {name=x7 VGND=GND VNB=GND VPB=vdd VPWR=vdd prefix=sky130_fd_sc_hd__ }
C {iopin.sym} 3680 -690 0 0 {name=p4 lab=buf16_out}
C {vsource.sym} 2480 -610 0 0 {name=Vsel0 value=\{p_sel0\}}
C {vsource.sym} 2510 -570 0 0 {name=Vsel1 value=\{p_sel1\}}
C {vsource.sym} 2540 -530 0 0 {name=Vsel2 value=\{p_sel2\}}
C {vsource.sym} 2570 -490 0 0 {name=Vsel3 value=\{p_sel3\}}
C {lab_wire.sym} 2550 -640 0 0 {name=l11 sig_type=std_logic lab=vsel0}
C {lab_wire.sym} 2580 -630 0 0 {name=l12 sig_type=std_logic lab=vsel1}
C {lab_wire.sym} 2600 -620 0 0 {name=l13 sig_type=std_logic lab=vsel2}
C {lab_wire.sym} 2630 -610 0 0 {name=l14 sig_type=std_logic lab=vsel3}
C {lab_wire.sym} 2760 -700 0 0 {name=l15 sig_type=std_logic lab=net1}
C {lab_wire.sym} 2760 -560 0 0 {name=l16 sig_type=std_logic lab=net2}
