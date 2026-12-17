import numpy as np

data = np.loadtxt("vco_trnoise.txt")
t, v = data[:, 0], data[:, 1]
vmid = 0.9

# Linear-interpolated rising-edge zero crossings
idx = np.where((v[:-1] < vmid) & (v[1:] >= vmid))[0]
t_cross = t[idx] + (vmid - v[idx]) / (v[idx+1] - v[idx]) * (t[idx+1] - t[idx])

periods = np.diff(t_cross)
T0 = np.mean(periods)
f0 = 1.0 / T0
sigma_T = np.std(periods, ddof=1)  # cycle-to-cycle / period jitter (s)

print(f"f0 = {f0/1e9:.4f} GHz | sigma_T = {sigma_T*1e12:.3f} ps")
for df in [1e5, 1e6, 1e7]:
    # White-noise phase noise approximation: L(df) = 10*log10(sigma_T^2 * f0^3 / df^2)
    L_dBc = 10.0 * np.log10((sigma_T**2) * (f0**3) / (df**2))
    print(f"  L({df/1e6:g} MHz) ≈ {L_dBc:.1f} dBc/Hz")

