import numpy as np
import matplotlib.pyplot as plt

for vc in ["0.5", "0.8", "0.9", "1.5"]:
    d = np.loadtxt(f"wave_vc_{vc}.txt")
    t = d[:, 0] * 1e9  # ns
    vout, vbuf, n3, n4, n5 = d[:, 1], d[:, 3], d[:, 5], d[:, 7], d[:, 9]

    fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(10, 6))
    # Top: wide steady-state view (check for sparse pulses / envelope droop)
    ax1.plot(t, vout, label="v(out)")
    ax1.plot(t, vbuf, label="v(buf16_out)", alpha=0.7)
    ax1.set_title(f"Steady-State Output (Vctrl = {vc} V)")
    ax1.set_ylabel("Voltage (V)")
    ax1.legend()

    # Bottom: zoomed 3 ns window of internal ring nodes (check 120° spacing & swing)
    #m = (t >= 40.0) & (t <= 43.0)

    # Bottom: zoomed 6 ns window of internal ring nodes (check 120° spacing & swing)
    m = (t >= 100.0) & (t <= 106.0)

    ax2.plot(t[m], n3[m], label="x1.net3")
    ax2.plot(t[m], n4[m], label="x1.net4")
    ax2.plot(t[m], n5[m], label="x1.net5")
    ax2.plot(t[m], vout[m], "--", label="v(out)", color="k")
    ax2.set_title(f"Internal Ring Nodes Zoom (Vctrl = {vc} V)")
    ax2.set_xlabel("Time (ns)")
    ax2.set_ylabel("Voltage (V)")
    ax2.legend()

    plt.tight_layout()
    plt.savefig(f"wave_vc_{vc}.png", dpi=150)
    plt.close(fig)

