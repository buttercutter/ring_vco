v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
N 410 -410 460 -410 { lab=vdd}
N 410 -270 460 -270 { lab=vss}
N 350 -410 370 -410 { lab=clk}
N 350 -410 350 -270 { lab=clk}
N 350 -270 370 -270 { lab=clk}
N 410 -500 410 -440 { lab=vdd}
N 410 -240 410 -160 { lab=vss}
N 270 -340 350 -340 { lab=clk}
N 630 -500 630 -450 { lab=vss}
N 520 -500 600 -500 { lab=vss}
N 660 -500 740 -500 { lab=vss}
N 630 -590 630 -540 { lab=clk}
N 650 -170 650 -120 { lab=vdd}
N 650 -80 650 -30 { lab=clk}
N 410 -380 550 -380 { lab=vdd}
N -140 -510 -60 -510 { lab=vdd}
N -140 -170 -60 -170 { lab=vss}
N 540 -120 620 -120 { lab=vdd}
N 680 -120 760 -120 { lab=vdd}
N 410 -300 550 -300 { lab=vss}
C {sky130_fd_pr/pfet_01v8.sym} 390 -410 0 0 {name=M3
L=0.15
W=0.72
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {sky130_fd_pr/nfet_01v8.sym} 390 -270 0 0 {name=M4
L=0.15
W=0.36
nf=1 
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {lab_wire.sym} 460 -410 0 0 {name=l10 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 460 -270 0 0 {name=l11 sig_type=std_logic lab=vss}
C {lab_wire.sym} 510 -380 0 1 {name=l17 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 410 -480 0 1 {name=l18 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 410 -210 0 0 {name=l19 sig_type=std_logic lab=vss}
C {sky130_fd_pr/nfet_01v8.sym} 630 -520 1 0 {name=M14
L=0.15
W=0.84
nf=1 
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=nfet_01v8
spiceprefix=X
}
C {lab_wire.sym} 630 -460 1 0 {name=l39 sig_type=std_logic lab=vss}
C {lab_wire.sym} 630 -550 1 0 {name=l37 sig_type=std_logic lab=clk}
C {sky130_fd_pr/pfet_01v8.sym} 650 -100 3 0 {name=M9
L=0.15
W=0.42
nf=1
mult=1
ad="'int((nf+1)/2) * W/nf * 0.29'" 
pd="'2*int((nf+1)/2) * (W/nf + 0.29)'"
as="'int((nf+2)/2) * W/nf * 0.29'" 
ps="'2*int((nf+2)/2) * (W/nf + 0.29)'"
nrd="'0.29 / W'" nrs="'0.29 / W'"
sa=0 sb=0 sd=0
model=pfet_01v8
spiceprefix=X
}
C {lab_wire.sym} 650 -170 3 0 {name=l41 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 650 -40 1 0 {name=l46 sig_type=std_logic lab=clk}
C {ipin.sym} 270 -340 0 0 {name=p1 lab=clk}
C {iopin.sym} -140 -510 0 1 {name=p2 lab=vdd}
C {iopin.sym} -140 -170 0 1 {name=p3 lab=vss}
C {lab_wire.sym} 530 -500 0 1 {name=l2 sig_type=std_logic lab=vss}
C {lab_wire.sym} 710 -500 0 1 {name=l3 sig_type=std_logic lab=vss}
C {lab_wire.sym} 560 -120 0 1 {name=l4 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 720 -120 0 1 {name=l5 sig_type=std_logic lab=vdd}
C {lab_wire.sym} 510 -300 0 1 {name=l6 sig_type=std_logic lab=vss}
