import pandas as pd, numpy as np, matplotlib.pyplot as plt

df = pd.read_csv("vco_mc_30.csv", sep=r"\s+")
f = df["fvco"] / 1e9
mean, std = f.mean(), f.std(ddof=1)
print(f"N={len(f)} | mean={mean:.3f} GHz | sigma={std*1e3:.2f} MHz ({std/mean*100:.2f}%) | mean+/-3s = {mean-3*std:.3f} - {mean+3*std:.3f} GHz")

plt.hist(f, bins=10, edgecolor="black", alpha=0.75)
plt.axvline(mean, color="r", linestyle="--", label=f"Mean = {mean:.3f} GHz")
plt.xlabel("Oscillation Frequency (GHz)")
plt.ylabel("Count")
plt.title("VCO Monte Carlo Frequency Histogram (N=30)")
plt.legend()
plt.grid(True, linestyle="--", alpha=0.5)
plt.tight_layout()
plt.savefig("vco_mc_hist.png", dpi=150)

