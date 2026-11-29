# D-2026-11-29-godot-private-for-now — the Godot version stays private

Date: 2026-11-29 (decided by John on 28 October 2026)
Status: Active

- **Context:** the Godot port was ready to try. A web build could have gone on GitHub Pages beside the web
  game, which is already public.
- **Options:** publish a web build online; or hand out private builds only.
- **Decision:** private only. John: "so i don;t want it online and public yet then". Builds are a Windows exe
  and a debug-signed Android APK, passed between John's own devices by Tailscale Taildrop.
- **Why:** John's choice.
- **Consequences:** do not publish the Godot build, add it to the Pages site, or expose it through a public
  link without John asking. This replaces the "hosted over HTTPS" step in D-2026-10-28-godot-port for now.
