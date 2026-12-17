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
.lib /foss/pdks/sky130A/libs.tech/ngspice/sky130.lib.spice ff
.param MC_PR_SWITCH=0
.temp 125
.param vdd_par = 1.98
.include /foss/pdks/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"}
C {code_shown.sym} 2890 -530 0 0 {name=s2 only_toplevel=false value="*V1 vctrl GND 0.9
V1 vctrl GND pwl(0, 0, 1n, 0, 1.1n, 0.9, 2n, 0.9, 2.1n, \{vcontrol_par\})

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
  let do_vctrl_sweep = 1
  let do_dimensions_sweep = 0
  let do_2dimensions_sweep = 0
  let do_paracap_sweep = 0

  set t_start = 0
  set t_step = 10p
  let expected_frequency_vec = 1G
  let nperiods_vec = 70
  let t_stop_vec = nperiods_vec / expected_frequency_vec
  set t_stop = $&t_stop_vec

  alterparam t_start_par = $t_start
  alterparam t_step_par = $t_step
  alterparam t_stop_par = $t_stop
  reset

  let vdd_val = 1.98
  let vmid_val = 0.5 * vdd_val
  set vmid = $&vmid_val

  let do_mc_sweep = 0

  if do_mc_sweep = 1
    echo iter tvco fvco idd_avg duty_out > vco_mc_30.csv

    let vdd_val  = 1.8
    let vmid_val = 0.5 * vdd_val
    set vmid     = $&vmid_val

    * Fix operating point (e.g., Band 1 = 0b0001, Vctrl = 0.9 V)
    alterparam p_sel0 = 1.8
    alterparam p_sel1 = 0
    alterparam p_sel2 = 0
    alterparam p_sel3 = 0
    alterparam vcontrol_par = 0.9

    let mc_run = 1
    while mc_run le 30
      reset
      tran 2p 70n 0 2p

      meas tran t_ncyc   TRIG v(out) VAL=$vmid TD=25n RISE=2 TARG v(out) VAL=$vmid TD=25n RISE=22
      meas tran idd_avg  AVG i(vmeas_current_vdd) from=25n to=65n
      meas tran vout_avg AVG v(out) from=25n to=65n

      let tvco     = t_ncyc / 20
      let fvco     = 1 / tvco
      let duty_out = 100 * vout_avg / vdd_val

      echo $&mc_run $&tvco $&fvco $&idd_avg $&duty_out >> vco_mc_30.csv
      destroy $curplot
      let mc_run = mc_run + 1
    end
  end


  if do_vctrl_sweep = 1
    echo band vctrl_set vctrl_avg tvco fvco vhigh vlow idd_avg idd_rms ignd_avg ignd_rms im26_avg im26_rms duty_out duty_buf16 > kvco_multiband.csv

    foreach band 1 3 7 15
      let b3 = floor($band / 8)
      let r3 = $band - 8 * b3
      let b2 = floor(r3 / 4)
      let r2 = r3 - 4 * b2
      let b1 = floor(r2 / 2)
      let b0 = r2 - 2 * b1

      let s0 = b0 * vdd_val
      let s1 = b1 * vdd_val
      let s2 = b2 * vdd_val
      let s3 = b3 * vdd_val

      set s0_var = $&s0
      set s1_var = $&s1
      set s2_var = $&s2
      set s3_var = $&s3

      let start_vctrl = 0.2
      let stop_vctrl  = 1.81
      let increment   = 0.1
      let vctrl_next  = start_vctrl

      while vctrl_next le stop_vctrl
        set vctrl_next_var = $&vctrl_next
        alterparam p_sel0 = $s0_var
        alterparam p_sel1 = $s1_var
        alterparam p_sel2 = $s2_var
        alterparam p_sel3 = $s3_var
        alterparam vcontrol_par = $vctrl_next_var
        reset

        if vctrl_next le 0.61
          set sw_step = 5p
          set sw_stop = 250n
          set sw_td   = 40n
          set sw_end  = 240n
          let ncyc    = 5
          set r_end   = 7
        else
          set sw_step = 2p
          set sw_stop = 70n
          set sw_td   = 25n
          set sw_end  = 65n
          let ncyc    = 20
          set r_end   = 22
        end

        tran $sw_step $sw_stop 0 $sw_step

        meas tran vctrl_avg AVG v(vctrl) from=$sw_td to=$sw_end
        meas tran vhigh     MAX v(out)   from=$sw_td to=$sw_end
        meas tran vlow      MIN v(out)   from=$sw_td to=$sw_end
        meas tran idd_avg   AVG i(vmeas_current_vdd) from=$sw_td to=$sw_end
        meas tran idd_rms   RMS i(vmeas_current_vdd) from=$sw_td to=$sw_end
        meas tran ignd_avg  AVG i(vmeas_current_gnd) from=$sw_td to=$sw_end
        meas tran ignd_rms  RMS i(vmeas_current_gnd) from=$sw_td to=$sw_end
        meas tran im26_avg  AVG @m.x1.xm26.msky130_fd_pr__nfet_01v8[id] from=$sw_td to=$sw_end
        meas tran im26_rms  RMS @m.x1.xm26.msky130_fd_pr__nfet_01v8[id] from=$sw_td to=$sw_end
        meas tran vout_avg AVG v(out)       from=$sw_td to=$sw_end
        meas tran vbuf_avg AVG v(buf16_out) from=$sw_td to=$sw_end
        
        let duty_out   = 100 * vout_avg / vdd_val
        let duty_buf16 = 100 * vbuf_avg / vdd_val

        let vpp = vhigh - vlow
        if vpp > 0.5
          let t_ncyc = -1
          meas tran t_ncyc TRIG v(out) VAL=$vmid TD=$sw_td RISE=2 TARG v(out) VAL=$vmid TD=$sw_td RISE=$r_end

          if t_ncyc > 0
            let tvco = t_ncyc / ncyc
            let fvco = 1 / tvco
            echo $band $vctrl_next_var $&vctrl_avg $&tvco $&fvco $&vhigh $&vlow $&idd_avg $&idd_rms $&ignd_avg $&ignd_rms $&im26_avg $&im26_rms $&duty_out $&duty_buf16 >> kvco_multiband.csv
          else
            echo $band $vctrl_next_var $&vctrl_avg NaN NaN $&vhigh $&vlow $&idd_avg $&idd_rms $&ignd_avg $&ignd_rms $&im26_avg $&im26_rms $&duty_out $&duty_buf16 >> kvco_multiband.csv
          end
        else
          echo $band $vctrl_next_var $&vctrl_avg NaN NaN $&vhigh $&vlow $&idd_avg $&idd_rms $&ignd_avg $&ignd_rms $&im26_avg $&im26_rms $&duty_out $&duty_buf16 >> kvco_multiband.csv
        end

        destroy $curplot
        let vctrl_next = vctrl_next + increment
      end
    end
  end

  if do_dimensions_sweep = 1
    let start_w = 1
    let stop_w = 8.1
    let increment = 1
    let w_next = start_w
    let iteration = 1

    while w_next le stop_w
      set w_next_var = $&w_next
      alterparam M5_and_M6_multiple = $w_next_var
      reset

      tran $t_step $t_stop $t_start
      print iteration
      echo Width_In_This_Iteration = $w_next_var

      set appendwrite true
      write 3-stage_cs-vco_tb_WITH_APPENDWRITE.raw all

      destroy $curplot
      let w_next = w_next + increment
      let iteration = iteration + 1
    end
  end

  if do_paracap_sweep = 1
    let start_paracap = 0f
    let stop_paracap = 3.1f
    let increment = 1f
    let paracap_next = start_paracap
    let iteration = 1

    while paracap_next le stop_paracap
      set paracap_next_var = $&paracap_next
      alterparam paracap = $paracap_next_var
      reset

      tran $t_step $t_stop $t_start
      print iteration
      echo paracap = $paracap_next_var

      set appendwrite true
      write 3-stage_cs-vco_tb_WITH_APPENDWRITE.raw all

      destroy $curplot
      let paracap_next = paracap_next + increment
      let iteration = iteration + 1
    end
  end

  if do_2dimensions_sweep = 1
    let start_w_pmos = 0.6
    let stop_w_pmos = 2.61
    let increment_w_pmos = 0.2
    let w_next_pmos = start_w_pmos

    let start_w_nmos = 0.6
    let stop_w_nmos = 1.61
    let increment_w_nmos = 0.2
    let w_next_nmos = start_w_nmos

    let iteration = 1
    set w_next_pmos_var = $&start_w_pmos
    set w_next_nmos_var = $&start_w_nmos

    while w_next_pmos le stop_w_pmos
      while w_next_nmos le stop_w_nmos
        alterparam W_m5 = $w_next_pmos_var
        alterparam W_m6 = $w_next_nmos_var
        reset

        tran $t_step $t_stop $t_start
        print iteration
        echo Width_PMOS_In_This_Iteration = $w_next_pmos_var
        echo Width_NMOS_In_This_Iteration = $w_next_nmos_var

        set appendwrite true
        write 3-stage_cs-vco_tb_WITH_APPENDWRITE.raw all

        destroy $curplot
        let w_next_nmos = w_next_nmos + increment_w_nmos
        set w_next_nmos_var = $&w_next_nmos
        let iteration = iteration + 1
      end

      let w_next_pmos = w_next_pmos + increment_w_pmos
      set w_next_pmos_var = $&w_next_pmos
      let w_next_nmos = start_w_nmos
      set w_next_nmos_var = $&w_next_nmos
    end
  end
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
