# Wildlife Explorer — Task Board

> Written for agentic assistants (Claude Code, GitHub Copilot). Read `AI.md` first, then `AGENTS.md`.
> Each task ends with a **Done when** check.
>
> **Rules for this file** (see `AGENTS.md`):
> 1. Holds only **open / planned** work. When a task is DONE, **move it into `CHANGELOG.md`**.
> 2. Solo project today — no single-writer concern yet.
> 3. Commit straight to `main` — no branch-per-task.
>
> Tasks below are reformatted from `CURRENT_CODE_REVIEW.md`'s "Next detailed review priorities" — not
> newly invented. `CURRENT_CODE_REVIEW.md` itself is left as-is (it's this repo's existing milestone
> baseline record, a different purpose than an open-work tracker).

---

> **Format note (2026-07-28):** split from a single `docs/TASK_BOARD.md` into `TASK_BOARD_NOW.md`/`_SOON.md`/`_NEXT.md`/`_SOMEDAY.md` by the existing four bands — see `decisions/2026/D-2026-07-28-wildlife-explorer-task-board-split.md`. Same rules apply to all four files.

---

# 🟢 SOMEDAY — long-term, no current plan

Not urgent, not scheduled, but worth keeping on record so they aren't lost.

- **PWA manifest and install icons** — the full Progressive Web App roadmap item, beyond just the
  favicon housekeeping task above.
- **Localization / i18n** — not mentioned anywhere; only relevant if the game grows beyond English.

---

## Try the Godot web build in a browser and decide where to host it — BLOCKED
The Godot port has been checked with headless tests and rendered screenshots, but not run as a web build in a browser (it needs HTTPS) or on a touch device.
**Blocked until John asks:** John does not want it online or public yet (D-2026-11-29-godot-private-for-now).
**Hosting decided 7 Dec 2026 (D-2026-12-07-decision-briefs-round-1):** keep it a local build. Still open: play it in a browser on a real device.
**Effort:** medium · **Risk:** medium — hosting choice is the user's call, and the web build is about 85 MB (45 MB data + 39 MB engine).

```text
1. scripts/build-godot-web.sh, then serve godot/build/web over HTTPS (or http://localhost on the same machine).
2. Open it on a phone and a desktop: tap through Start, Park (quest), Camper -> a biome, camera, mini games; listen for sound.
3. Fix anything that looks or feels wrong. Then decide: host beside the web game on GitHub Pages, or keep it as a local build.
```

**Done when:** the web build has been played on a real device, the user has chosen a hosting option, and `npm run check` and `npm run check:godot` pass.


---
