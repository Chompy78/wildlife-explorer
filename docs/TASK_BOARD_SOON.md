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

# 🟠 SOON — housekeeping, process and QA gaps

Found during a 2026-07-20 project status review — not blocked by the Scope boundary, just not done yet.

All tasks from this band are graduated to `CHANGELOG.md` as of 2026-07-30. "Decide whether to introduce
a PR-gated workflow" resolved same-day — the user chose to keep committing straight to `main` for now —
see `DECISIONS.md`'s `D-2026-07-30-pr-gate-still-deferred`.

---

## List what the web version has that the Godot version lacks — TODO
A short gap list in `docs/godot-gaps.md`, so the move to Godot (the project goal) has a known size. Added by the unstick sweep, 9 Dec 2026.
**Effort:** low · **Risk:** low — reading and writing a list only; no game code changes.

```text
1. Walk AI.md's "Implemented" list and src/ (components, data, state) against godot/scripts and godot/data.
2. For each feature write: in both / web only / Godot only, with the file that shows it.
3. Note any save-data difference (web schema version 9 vs godot/autoload/save.gd) as Risk: medium.
4. Do not decide what to port; that is Indie's and John's choice.
```

**Done when:** `docs/godot-gaps.md` lists every AI.md "Implemented" item with its status, and `npm run check` and `npm run check:godot` still pass.

---
