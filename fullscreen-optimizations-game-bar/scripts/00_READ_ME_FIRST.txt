ALCHEMY measurement scripts - v2 (auto-detect + apply-check)
===========================================================
Goal: zero manual paths, and every cell PROVES it applied before you capture.
No more "did the FSO key target the right exe" guesswork - it can't be wrong now.

-------------------------------------------------------------------
STEP 0  (ONCE per session, with the game OPEN):
    powershell -ExecutionPolicy Bypass -File detect_game.ps1 -Name cs2

    This resolves the EXACT running cs2.exe path and writes game_target.bat.
    Every cell script + capture.bat then reads that one file.
    For another game: run detect_game.ps1 with NO -Name and alt-tab into the
    game during the 5-second countdown.

STEP 1-3  (per cell, as Administrator):
    1. Set the cell:            cell_C1_fso_off.bat
       -> prints an APPLY CHECK:  [ OK ] / [FAIL] per setting, then
          RESULT: ALL APPLIED   or   RESULT: APPLY FAILED.
          If anything says FAIL, do NOT capture - fix it first.
    2. REBOOT, launch the game, warm up (same scene/view every time).
    3. Capture 5 runs:          capture.bat C1 1  ...  capture.bat C1 5
       -> each prints a SANITY line: frames + process + dominant PresentMode.
          Expect: FSO on -> Hardware: Independent Flip
                  FSO off -> Hardware: Legacy Flip
          "Composed: ..." = borderless = INVALID, redo that cell.

LATENCY PASS: during the 90s capture, click at a steady cadence and move the
mouse, so the ClickToPhoton / input-to-display columns populate
(needs >=400 input-carrying frames). A still capture says nothing about input.

-------------------------------------------------------------------
FILES
  detect_game.ps1    run once (game open) -> writes game_target.bat
  game_target.bat    AUTO-GENERATED. do NOT edit by hand.
  cell_C0..C3.bat    set FSO / Game Bar per cell + APPLY CHECK (auto path)
  capture.bat        PresentMon capture + post-capture SANITY CHECK
  check_capture.ps1  the sanity check (called by capture.bat)
  restore_defaults.bat / 00_backup_and_restorepoint.bat / analyze.py  (unchanged)

NOTE: if you use your own ETW-GameTrace harness to CAPTURE, that's fine - the
important part here is the cell_*.bat APPLY CHECK, which guarantees the FSO /
Game Bar state is correct (and bound to the right exe) before you record.
