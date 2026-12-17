#!/usr/bin/env python3
"""
Automated PVT Corner + Monte Carlo Runner & Verification Spreadsheet Builder
for 3-stage_cs-vco_dp9 (SkyWater 130 nm / ngspice).

Usage:
  python run_vco_verification.py --netlist 3-stage_cs-vco_tb.spice --mode fast
  python run_vco_verification.py --netlist 3-stage_cs-vco_tb.spice --mode full --jobs 4
"""
import argparse
import concurrent.futures
import io
import os
import re
import subprocess
from pathlib import Path
import numpy as np
import pandas as pd

PDK_LIB = "/foss/pdks/sky130A/libs.tech/ngspice/sky130.lib.spice"

# For fast design iterations, replace  FAST_CORNERS  in  run_vco_verification.py  with just
# tt_nom ,  ss_lowV_cold ,  ff_highV_hot ,  ff_highV_cold ,  sf_lowV_cold , and  fs_lowV_hot 
# (6 corners instead of 17).
FAST_CORNERS = [
    ("tt_nom",        "tt", 1.80,   27),  # Nominal baseline
    ("ss_lowV_cold",  "ss", 1.62,  -40),  # Worst fmax (2.466 GHz)
    ("ff_highV_hot",  "ff", 1.98,  125),  # Worst fmin (2.665 GHz @ 0.5V)
    ("ff_highV_cold", "ff", 1.98,  -40),  # Worst Pdc (2.14 mW) & KVCO (24.8 GHz/V)
    ("sf_lowV_cold",  "sf", 1.62,  -40),  # Worst low duty cycle (34.5%)
    ("fs_lowV_hot",   "fs", 1.62,  125),  # Worst high duty cycle (68.2%)
]

FULL_CORNERS = [("tt_nom", "tt", 1.80, 27)] + [
    (f"{p}_{'lowV' if v < 1.8 else 'highV'}_{'cold' if t < 0 else 'hot'}", p, v, t)
    for p in ("ff", "ss", "sf", "fs")
    for v in (1.62, 1.98)
    for t in (-40, 125)
]


def patch_netlist(base_spice: str, corner: str, vdd: float, temp: int,
                  csv_out: str, do_vctrl: int = 1, do_mc: int = 0) -> str:
    txt = base_spice
    txt = re.sub(r"^\.lib\s+.*sky130\.lib\.spice\s+\S+",
                 f".lib {PDK_LIB} {corner}", txt, flags=re.M)
    txt = re.sub(r"^\.param\s+MC_PR_SWITCH\s*=.*$",
                 "* MC_PR_SWITCH disabled for corner sweep" if not do_mc else ".param MC_PR_SWITCH=1",
                 txt, flags=re.M)
    txt = re.sub(r"^\.temp\s+\S+", f".temp {temp}", txt, flags=re.M)
    txt = re.sub(r"^\.param\s+vdd_par\s*=\s*\S+", f".param vdd_par = {vdd}", txt, flags=re.M)
    txt = re.sub(r"let\s+vdd_val\s*=\s*\S+", f"let vdd_val = {vdd}", txt)
    txt = re.sub(r"let\s+do_vctrl_sweep\s*=\s*\d+", f"let do_vctrl_sweep = {do_vctrl}", txt)
    txt = re.sub(r"let\s+do_mc_sweep\s*=\s*\d+", f"let do_mc_sweep = {do_mc}", txt)
    txt = txt.replace("kvco_multiband.csv", csv_out)
    txt = txt.replace("\u2009", " ")
    return txt


def run_one_corner(args):
    name, proc, vdd, temp, base_spice, workdir = args
    spice_path = workdir / f"tb_{name}.spice"
    log_path   = workdir / f"sim_{name}.log"
    csv_path   = workdir / f"kvco_{name}.csv"

    patched = patch_netlist(base_spice, proc, vdd, temp, str(csv_path), do_vctrl=1, do_mc=0)
    spice_path.write_text(patched)
    subprocess.run(["ngspice", "-b", str(spice_path), "-o", str(log_path)], check=False)
    return name, proc, vdd, temp, csv_path


def summarize_corner(name, proc, vdd, temp, csv_path: Path) -> dict:
    if not csv_path.exists():
        return {"corner": name, "process": proc, "vdd_V": vdd, "temp_C": temp, "status": "MISSING_CSV"}
    raw = csv_path.read_text().replace("\u2009", " ")
    df = pd.read_csv(io.StringIO(raw), sep=r"\s+").apply(pd.to_numeric, errors="coerce")
    valid = df.dropna(subset=["fvco"])
    if valid.empty:
        return {"corner": name, "process": proc, "vdd_V": vdd, "temp_C": temp, "status": "NO_OSC"}

    b1 = valid[valid["band"] == 1]
    b15 = valid[valid["band"] == 15]
    b1_09 = b1[np.isclose(b1["vctrl_set"], 0.9, atol=0.02)]

    # Peak KVCO in Band 1
    kvco_b1 = np.max(np.diff(b1["fvco"]) / np.diff(b1["vctrl_avg"])) / 1e9 if len(b1) >= 2 else np.nan
    # Linearity R^2 in Band 1 over 0.7-1.1V
    lin = b1[(b1["vctrl_set"] >= 0.7) & (b1["vctrl_set"] <= 1.1)]
    if len(lin) >= 3:
        x, y = lin["vctrl_avg"].to_numpy(), lin["fvco"].to_numpy() / 1e9
        p = np.polyfit(x, y, 1)
        yh = np.polyval(p, x)
        r2 = 1.0 - np.sum((y - yh) ** 2) / np.sum((y - y.mean()) ** 2)
    else:
        r2 = np.nan

    duty_12_18 = valid[valid["vctrl_set"] >= 1.2]["duty_out"] if "duty_out" in valid else pd.Series(dtype=float)

    return {
        "corner": name,
        "process": proc.upper(),
        "vdd_V": vdd,
        "temp_C": temp,
        "fmin_MHz": round(valid["fvco"].min() / 1e6, 2),
        "fmax_GHz": round(b15["fvco"].max() / 1e9, 3) if not b15.empty else np.nan,
        "f_b1_0p9V_GHz": round(b1_09["fvco"].iloc[0] / 1e9, 3) if not b1_09.empty else np.nan,
        "peak_kvco_b1_GHz_V": round(kvco_b1, 2),
        "r2_b1_0p7_1p1V": round(r2, 4) if not np.isnan(r2) else np.nan,
        "max_pdc_mW": round(valid["idd_avg"].abs().max() * vdd * 1e3, 3),
        "duty_b1_0p9V_pct": round(b1_09["duty_out"].iloc[0], 2) if ("duty_out" in b1_09 and not b1_09.empty) else np.nan,
        "duty_min_1p2_1p8V_pct": round(duty_12_18.min(), 2) if not duty_12_18.empty else np.nan,
        "duty_max_1p2_1p8V_pct": round(duty_12_18.max(), 2) if not duty_12_18.empty else np.nan,
        "status": "OK",
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--netlist", default="3-stage_cs-vco_tb.spice")
    ap.add_argument("--mode", choices=["fast", "full"], default="fast")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--outdir", default="pvt_results")
    args = ap.parse_args()

    workdir = Path(args.outdir)
    workdir.mkdir(exist_ok=True)
    base_spice = Path(args.netlist).read_text()
    corners = FAST_CORNERS if args.mode == "fast" else FULL_CORNERS

    tasks = [(n, p, v, t, base_spice, workdir) for (n, p, v, t) in corners]
    summary_rows = []
    with concurrent.futures.ProcessPoolExecutor(max_workers=args.jobs) as ex:
        for res in ex.map(run_one_corner, tasks):
            summary_rows.append(summarize_corner(*res))

    table = pd.DataFrame(summary_rows)
    table.to_csv(workdir / "vco_verification_table.csv", index=False)
    try:
        table.to_excel(workdir / "vco_verification_table.xlsx", index=False)
    except Exception:
        pass

    print(table.to_string(index=False))
    ok = table[table["status"] == "OK"]
    if not ok.empty:
        print("\n=== WORST-CASE CORNERS ===")
        print("Lowest fmax :", ok.loc[ok["fmax_GHz"].idxmin(), ["corner", "fmax_GHz"]].to_dict())
        print("Highest Pdc :", ok.loc[ok["max_pdc_mW"].idxmax(), ["corner", "max_pdc_mW"]].to_dict())
        print("Highest KVCO:", ok.loc[ok["peak_kvco_b1_GHz_V"].idxmax(), ["corner", "peak_kvco_b1_GHz_V"]].to_dict())


if __name__ == "__main__":
    main()
