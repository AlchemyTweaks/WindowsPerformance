#!/usr/bin/env python3
# Parse PresentMon CSVs under ../results/<CELL>/*.csv and print per-cell metrics.
# Stdlib only (no pandas). Works with PresentMon 1.x and 2.x headers (auto-detect columns).
# Run from the scripts folder:  python analyze.py
# Metrics: avg FPS, P1/P0.1 (percentile), worst-1%/0.1% average FPS, frametime p99, stutter, latency proxy, PresentMode.

import csv, glob, os, statistics as st
from collections import Counter

FT_COLS = ['msbetweenpresents', 'frametime', ' msbetweenpresents']
LAT_COLS = ['msuntildisplayed', 'displaylatency']
PM_COLS = ['presentmode']
DROP_COLS = ['dropped']

def pct(s, p):
    if not s:
        return float('nan')
    k = (len(s) - 1) * (p / 100.0)
    f = int(k); c = min(f + 1, len(s) - 1)
    if f == c:
        return s[f]
    return s[f] + (s[c] - s[f]) * (k - f)

def find_col(header, cands):
    low = [h.strip().lower() for h in header]
    for cand in cands:
        for i, h in enumerate(low):
            if h == cand.strip():
                return i
    for cand in cands:
        for i, h in enumerate(low):
            if cand.strip() in h:
                return i
    return -1

def analyze_file(path):
    with open(path, newline='', encoding='utf-8', errors='ignore') as f:
        rows = list(csv.reader(f))
    if len(rows) < 5:
        return None
    header = rows[0]
    fi = find_col(header, FT_COLS)
    if fi < 0:
        print('  !! no frametime column in', os.path.basename(path), '-> header:', header[:8])
        return None
    li = find_col(header, LAT_COLS)
    pi = find_col(header, PM_COLS)
    di = find_col(header, DROP_COLS)
    ft, lat, pm = [], [], []
    for row in rows[1:]:
        if len(row) <= fi:
            continue
        try:
            v = float(row[fi])
        except ValueError:
            continue
        if v <= 0 or v > 1000:
            continue
        if 0 <= di < len(row) and row[di].strip().lower() in ('1', 'true'):
            continue
        ft.append(v)
        if 0 <= li < len(row):
            try:
                lat.append(float(row[li]))
            except ValueError:
                pass
        if 0 <= pi < len(row):
            pm.append(row[pi].strip())
    if len(ft) < 30:
        return None
    s = sorted(ft)
    mean_ft = sum(ft) / len(ft)
    n1 = max(1, int(len(s) * 0.01)); n01 = max(1, int(len(s) * 0.001))
    worst1 = s[-n1:]; worst01 = s[-n01:]
    med = st.median(ft)
    return dict(
        frames=len(ft),
        avg_fps=1000.0 / mean_ft,
        p1_fps=1000.0 / pct(s, 99.0),
        p01_fps=1000.0 / pct(s, 99.9),
        low1_fps=1000.0 / (sum(worst1) / len(worst1)),
        low01_fps=1000.0 / (sum(worst01) / len(worst01)),
        p99_ft=pct(s, 99.0),
        std_ft=st.pstdev(ft),
        stutter=100.0 * sum(1 for x in ft if x > 2 * med) / len(ft),
        latency=(sum(lat) / len(lat)) if lat else float('nan'),
        pm=Counter(pm).most_common(1)[0][0] if pm else 'n/a',
    )

def agg(vals):
    vals = [v for v in vals if v == v]
    if not vals:
        return float('nan'), float('nan')
    return sum(vals) / len(vals), (st.pstdev(vals) if len(vals) > 1 else 0.0)

def main():
    base = os.path.join(os.path.dirname(__file__), '..', 'results')
    cells = sorted(d for d in glob.glob(os.path.join(base, 'C*')) if os.path.isdir(d))
    if not cells:
        print('No results/C* folders found. Capture first.')
        return
    print(f"{'cell':<6}{'avgFPS':>9}{'P1':>8}{'P0.1':>8}{'1%low':>8}{'0.1%low':>9}{'p99ft':>8}{'stut%':>7}{'lat':>8}  PresentMode  (runs)")
    for cell in cells:
        name = os.path.basename(cell)
        files = sorted(f for f in glob.glob(os.path.join(cell, '*.csv')))
        res = [r for r in (analyze_file(f) for f in files) if r]
        if not res:
            print(f"{name:<6}  (no valid runs)")
            continue
        def col(k):
            return agg([r[k] for r in res])
        a = col('avg_fps'); p1 = col('p1_fps'); p01 = col('p01_fps')
        l1 = col('low1_fps'); l01 = col('low01_fps'); p99 = col('p99_ft')
        stu = col('stutter'); lat = col('latency')
        pm = Counter(r['pm'] for r in res).most_common(1)[0][0]
        print(f"{name:<6}{a[0]:>9.1f}{p1[0]:>8.1f}{p01[0]:>8.1f}{l1[0]:>8.1f}{l01[0]:>9.1f}{p99[0]:>8.2f}{stu[0]:>7.1f}{lat[0]:>8.2f}  {pm}  (n={len(res)})")
    print("\nNotes: FPS higher=better; p99ft/stutter/lat lower=better. P1/P0.1 = percentile-based lows;")
    print("1%low/0.1%low = average of the slowest 1%/0.1% frames. Check PresentMode to confirm flip vs exclusive.")
    print("A difference inside the run-to-run spread is noise, not a result.")

if __name__ == '__main__':
    main()
