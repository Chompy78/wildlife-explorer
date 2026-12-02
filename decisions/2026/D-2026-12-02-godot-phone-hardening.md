# D-2026-12-02-godot-phone-hardening — harden the Android build before reading a crash log

Date: 2026-12-02 (work shipped 2026-11-05)
Status: Active

- **Context:** the Android build crashed and taps did nothing on John's phone. The real crash log has not been
  read; that needs Wireless debugging paired by John.
- **Options:** wait for the log before changing anything; or harden against the likely causes now.
- **Decision:** harden now, then still read the log. Shipped: scroll tap tolerance, bigger pins and travel
  buttons in the park, a bounded picture cache, safer saves (atomic write), safe-area padding, lazy and
  threaded sound synthesis, freed-node guards, a stress test (`godot/tests/monkey.tscn`) and phone screenshots
  (`godot/tests/shots_phone.tscn`).
- **Why:** each fix targets a plausible cause and is cheap and low-risk, while the log depends on John being
  available. These are guesses, so the log task stays open to confirm or find the real cause.
- **Distribution:** builds go to John's own devices by Tailscale Taildrop only, per
  D-2026-11-29-godot-private-for-now. No web hosting until John asks.
- **Consequences:** the board holds the crash-log, blank-band and install-and-report tasks; the web build
  hosting task moved to SOMEDAY, blocked.
