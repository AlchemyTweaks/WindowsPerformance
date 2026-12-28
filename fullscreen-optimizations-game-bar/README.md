# Fullscreen Optimizations & Xbox Game Bar: measured

A measured myth-check for the Alchemy Tweaks channel. Two settings almost every Windows "optimization" guide tells you to change for lower latency and more FPS:

- **Disable fullscreen optimizations** (a per-exe compatibility flag)
- **Turn off the Xbox Game Bar / Game DVR**

This repository holds the full protocol, the scripts, the per-cell reports, and the latency data, so the result is reproducible and auditable rather than a claim.

## Verdict

Measured on one machine, CS2, same practice spot every run:

- **Game Bar / Game DVR off: no measurable change** in FPS, frame time, or latency.
- **Fullscreen optimizations off: no real latency change.** The game genuinely switches to true exclusive fullscreen (PresentMon's PresentMode goes from Independent Flip to Legacy Flip), and PresentMon reports about 1.2 ms lower display latency. But a photodiode on the screen, reading the physical click-to-photon latency, shows no change: 11.94 ms versus 12.13 ms, inside the noise.
- That ~1.2 ms "win" is a PresentMon decomposition artifact in the exclusive path: its GPU-latency column collapses to a physically impossible 0.04 ms. A fullscreen game with optimizations on already runs Independent Flip, which is in the same latency class as true exclusive.

Bottom line: both are safe to leave at default for a game like this. The point is not that tweaks are fake. It is that a single software reading can be confidently wrong, and the only way to know is to measure the thing itself.

## FPS, frame times and click to light

| | Windows default (C0) | Fullscreen optimizations off (C1) | Game Bar off (C2) |
|---|---:|---:|---:|
| Average FPS | 324 | 331 | 326 |
| 1% low FPS (from P99 frame time) | 187 | 181 | 187 |
| Frame time, median | 2.74 ms | 2.62 ms | 2.72 ms |
| Frame time, P99 | 5.36 ms | 5.54 ms | 5.35 ms |
| Longest single frame | 8.0 ms | 7.4 ms | 7.7 ms |
| Click to light (OSLTT, average) | 11.9 ms | 12.1 ms | 12.0 ms |

- Each number is the mean of the five captures, except the longest frame, which is the worst of all five. Click to light is about 100 clicks per setting.
- I restarted once per setting, so I don't count gaps this small as proven, in either direction.
- A trace was running in all three. Compare the columns, not the FPS itself.
- The software latency reading is not in the table, because it doesn't match the screen. The verdict above and `analysis/FINDINGS.md` explain why.
- Average FPS comes from the average frame time. The 370 to 380 fps in the findings is the same data read from the median frame.

## Rig and scope

- One machine: AMD RX 5700 XT (driver 32.0.21045.29003), 1920x1080 at 144 Hz
- CS2 practice, fixed spot, 5 captures per cell, 60 s each, 5 s warm-up discarded, reboot between cells, protocol locked before the first capture
- The cells ran in order, not randomized, and in two passes: C0 and C1 in the final one, C2 and C3 in the one before it. A small gap between settings can also come from that.
- One rig, one title, one display. No generalization beyond that.

## Design (2x2 factorial)

| Cell | Fullscreen optimizations | Game Bar |
|------|--------------------------|----------|
| C0 (baseline)    | on  | on  |
| C1 (fso_off)     | off | on  |
| C2 (gamebar_off) | on  | off |
| C3 (both)        | off | off |

The main effects come from clean pairs: fullscreen optimizations from C0 vs C1, Game Bar from C0 vs C2.

## Layout

- `scripts/`: the harness: per-cell toggles, game detection, backup and restore.
- `data/<cell>/`: per cell: the fullscreen / present-mode report, the PresentMon latency summary, the frame-time stability report, a config snapshot, and the OSLTT photodiode latency table (100 shots, 99 in C2).
- `analysis/FINDINGS.md`: how to read the numbers and why the software versus hardware disagreement is the whole story.

## Tools

- PresentMon: software present and latency timeline
- ETW / WPR: mechanism (present mode, frame time)
- OSLTT photodiode: physical click-to-photon latency, the arbiter

## Notes on this data

- Latency in the ETW summaries is a software input-to-display estimate, not photons. The physical latency verdict is the OSLTT photodiode table.
- C3 (both off) in this snapshot was captured in an earlier pass where the fullscreen-optimizations flag did not engage (its report still shows Independent Flip). The main-effect verdicts do not depend on C3. See `data/C3_both/_NOTE.txt`.
- Machine name, user name, and a custom power-plan name have been removed from these files. VBS / Hyper-V was running during capture, a common-mode condition across every cell.
