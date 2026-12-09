# D-2026-12-09 Make the Godot Android app report its own crashes

Status: Accepted (John's standing request, 9 Dec 2026: make the Android app work with the least involvement from him).

## Why
The Android build has crashed on John's Pixel since the first install, and its real error message has never
been read. Reading it needs John to pair Wireless debugging, and this server has no hardware virtualisation
(no `/dev/kvm`), so an Android emulator here would be far too slow to reproduce a crash. Waiting for the pairing
stalls everything. So the app now keeps its own crash clues.

## What
- `autoload/diag.gd` writes a "running" flag at start and removes it on a clean exit, pause or focus loss.
- If the flag is still there at the next start, the last run did not end cleanly. The app then builds a short
  report (Godot version, device model, graphics, memory, last screens visited, last lines of the log).
- `scripts/crash_notice.gd` shows it in plain words with a Copy report button. Nothing is sent anywhere
  (the Android preset still has no internet permission); John pastes it into the chat.
- File logging is switched on for the app.

## Cost and limits
Small. A crash that kills the app before anything is written leaves no log; the flag still shows that it
happened. This does not replace Wireless debugging; it makes the next run informative without it.
