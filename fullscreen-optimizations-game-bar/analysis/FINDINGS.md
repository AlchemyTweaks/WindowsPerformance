# Findings: how to read the numbers

## The disagreement is the finding

Two instruments watched the same change:

- **PresentMon (software):** with fullscreen optimizations off, median DisplayLatency drops from 4.97 ms to 3.78 ms, about -1.2 ms. It looks like a win.
- **OSLTT photodiode (hardware, click-to-photon):** 11.94 ms versus 12.13 ms (average of the `Display Latency` column; the total column adds 0.013 ms of click time to both). No change. If anything, fullscreen-optimizations-off is 0.18 ms worse, which is noise (t about 0.5).

They cannot both be right. The physical photodiode is the arbiter, because it only sees light leaving the panel.

## Why PresentMon is wrong here

In the exclusive (Legacy Flip) path, PresentMon's GPULatency column collapses to a median of 0.04 ms. That is 40 microseconds for a frame to reach the GPU, which is physically impossible. What actually happens is that in the exclusive path PresentMon attributes the same work to a different place on its timeline. The 1.2 ms did not leave the pipeline. It moved columns in a spreadsheet. The photodiode confirms the real latency did not move.

## Why it makes sense

A fullscreen game with optimizations ON already runs in Independent Flip, which bypasses the desktop compositor and sits in the same latency class as true exclusive fullscreen. Forcing the old exclusive path (fullscreen optimizations off) changes the present mode but not the latency class. This is by design in modern Windows.

## FPS and smoothness

Both cells run far above the 144 Hz display cap (frame times about 2.6 to 2.7 ms, roughly 370 to 380 fps) with 0% dropped frames. Any frame-rate difference is invisible at 144 Hz. Game Bar on versus off shows no measurable difference on any metric.

## Statistics

- OSLTT: 100 shots per cell (99 in C2), clean distribution from about 7 to 18 ms, mean about 12 ms. Fullscreen-optimizations on versus off difference is 0.18 ms, SE of the difference about 0.35 ms, not significant.
- ETW: 5 captures per cell, about 18,000 frames each after cleaning, medians stable to 0.01 ms across captures.

## What would change the verdict

A different title with an older exclusive-only path, a display without the headroom this one has, or a GPU-bound AAA scene could all behave differently. This result is specific to a CPU-light esports title on a high-refresh panel with frame-rate headroom. Measure before you claim.
