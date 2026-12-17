import numpy as np
import pandas as pd
import matplotlib.pyplot as plt

rows = []
with open("kvco_multiband.csv") as f:
    header = f.readline().split()
    for line in f:
        parts = line.split()
        if len(parts) == len(header):
            rows.append(parts)
        elif len(parts) == len(header) - 2:
            rows.append(parts[:3] + ["nan", "nan"] + parts[3:])

df = pd.DataFrame(rows, columns=header).apply(pd.to_numeric, errors="coerce")
valid = df.dropna(subset=["fvco"])

fig, ax = plt.subplots(figsize=(8, 5))
summary = []

for band, g in valid.groupby("band"):
    v = g["vctrl_avg"].to_numpy()
    f = g["fvco"].to_numpy()
    f_min, f_max = f.min(), f.max()
    tr_pct = (f_max - f_min) / (0.5 * (f_min + f_max)) * 100.0
    kvco = (f_max - f_min) / (v[-1] - v[0])
    summary.append((int(band), f_min, f_max, tr_pct, kvco))
    ax.plot(v, f / 1e9, "o-", label=f"band {int(band)} (0b{int(band):04b})")
    print(f"Band {int(band):2d} (0b{int(band):04b}): {f_min/1e6:7.2f} - {f_max/1e6:7.2f} MHz | TR = {tr_pct:6.2f}% | Avg KVCO = {kvco/1e9:.3f} GHz/V")

f_all_min = valid["fvco"].min()
f_all_max = valid["fvco"].max()
tr_all_pct = (f_all_max - f_all_min) / (0.5 * (f_all_min + f_all_max)) * 100.0
print(f"\nOverall: {f_all_min/1e6:.2f} - {f_all_max/1e6:.2f} MHz | Total TR = {tr_all_pct:.2f}%")

summary.sort(key=lambda x: x[1])
for i in range(len(summary) - 1):
    b1, _, fmax1, _, _ = summary[i]
    b2, fmin2, _, _, _ = summary[i + 1]
    overlap = (fmax1 - fmin2) / 1e6
    status = "overlap" if overlap >= 0 else "GAP"
    print(f"Band {b1} -> Band {b2}: {overlap:+.2f} MHz ({status})")

ax.set_xlabel("Control Voltage Vctrl (V)")
ax.set_ylabel("Frequency (GHz)")
ax.set_title("Multi-Band VCO Tuning Curves (vsel0-vsel3)")
ax.grid(True, linestyle="--", alpha=0.5)
ax.legend(fontsize=8)
plt.tight_layout()
plt.savefig("kvco_multiband.png", dpi=150)

