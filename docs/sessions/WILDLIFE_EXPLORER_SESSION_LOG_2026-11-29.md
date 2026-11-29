# Wildlife Explorer — Session Log

**Session dates:** 28 October to 5 November 2026 (wrapped up 29 November 2026)
**Covers:** the Godot version, private builds for Windows and Android, and fixing the Android app on a real phone

## AI Quick Summary

The session built out the remaining biomes, Alien Planet, mini games and camera feedback in the web game,
then ported the whole game to Godot 4. John did not want the Godot version online or public yet, so it was
built privately (Windows exe, Android APK) and sent by Tailscale Taildrop. On the phone the app crashed a
lot and tapping a location did nothing. Five rounds of fixes followed. None has been confirmed on a phone,
and the phone's real crash message has never been read. At close: 306 web tests, 419 Godot checks and a
158-screen smoke test pass.

## Delivery

The Windows zip and the APK are over the 30 MiB limit for sending a file in chat, so they went by Taildrop.
The Pixel and the laptop received builds without errors. Sends to the second phone (`stephs-s25`) failed
with "502 Bad Gateway", and it was never delivered there.

## The phone problems

The desktop test showed tapping logic was correct, so the fault had to be phone-specific. Wireless
debugging was explained but not set up, so every fix after that was a likely cause, not a confirmed one:

- taps lost to scrolling (no scroll tolerance), small pins;
- memory: unbounded picture cache, mipmaps, heavy blur;
- sound synthesised on the main thread at start-up and screen change;
- callbacks running on screens that had been closed;
- damaged-save handling, camera cutout and gesture bar, small buttons.

The most likely real finding came late, from screenshots at a tall phone shape: the Tutorial Park map was
squeezed into a thin window, leaving most pins out of sight. A row of large location buttons was added above
the map.

## Agents

John asked for heavy use of subagents to spend a weekly token allowance. Agents were given separate files
and only one at a time ran Godot, so they did not collide. Useful additions that came out of it: a
random-tap stress test (`godot/tests/monkey.tscn`), a phone-shape screenshot test
(`godot/tests/shots_phone.tscn`), web save-robustness tests, and a web-versus-Godot rules comparison that
found no real mismatch.

## Left open

- No phone result for the latest build, and no crash log.
- On tall screens the scrolling area does not use the extra height, leaving a blank band at the bottom. A
  quick fix pushed the bottom buttons off screen and was backed out.
- The Windows build, sound and real touch behaviour have not been tried on hardware.

## Process note

Commits in the phone-fix rounds used `git add -A`. The shared standard says to stage explicit paths. The
committed file list was checked at wrap-up and holds only this session's files.
