# Decision briefs for John

Source: the four task board files, `AGENTS.md` and the decision records. Two items are waiting on John's decision.

| Task | Options | Recommended |
|---|---|---|
| Try the Godot web build in a browser and decide where to host it | 2 | 1 |
| Privacy/data-handling statement (SOMEDAY list item, not a formal task) | 3 | 1 |

### Try the Godot web build in a browser and decide where to host it
- Question: Should the Godot web build be hosted publicly on GitHub Pages, or stay a private local build?
- Why it is stuck: the board marks it "BLOCKED" and says "Blocked until John asks: John does not want it online or public yet (D-2026-11-29-godot-private-for-now)".
- Options:
  1. Keep it as a local build. The web build is served from your own machine over `http://localhost` and tested there. This matches your 2026-11-29 decision. Cost: no hosting work. The board does not give a time for the local browser test, so [VERIFY] the time needed.
  2. Host it beside the web game on GitHub Pages. This would reverse the "private for now" decision. The build is about 85 MB (45 MB data and 39 MB engine). GitHub Pages is described as free in `D-2026-07-25-github-pages-deployment`. The files do not say whether Pages allows a site this size, or how long the work would take, so [VERIFY] both.
- Recommendation: Option 1, because you have said you do not want it online or public yet and nothing in the files says that has changed. The one fact I need from you is whether you now want it public.
- If John picks it: Option 1 means run `scripts/build-godot-web.sh`, serve `godot/build/web` locally and test it. Option 2 means record a new decision that replaces `D-2026-11-29-godot-private-for-now`, then add the hosting step.

### Privacy/data-handling statement
- Question: Should a short written statement that no data leaves the device be written now?
- Why it is stuck: the SOMEDAY list says the original trigger "has now fired" but it was "not auto-promoted to SOON/actioned without being asked", and it is "worth a deliberate call rather than staying buried here indefinitely".
- Options:
  1. Write the statement now. It would say all state is local-storage only. The board gives no effort rating, so [VERIFY] the time needed. The board names the audience as ages 8-14 and families.
  2. Leave it on the SOMEDAY list until a cloud-save feature is considered. No cost now. The board says a statement is "especially" wanted before any cloud-save, so the risk is that it is forgotten.
  3. Promote it to a task on the board with an effort and risk rating, and decide the timing later. Cost: a small board edit. [VERIFY] which band it would go in.
- Recommendation: Option 1 looks sensible, because the trigger has fired, the game is live on GitHub Pages and the audience includes children. The files do not say where the statement should go (in the game, README or Pages site), so John needs to supply that one fact.
- If John picks it: Option 1 means add a task to the board with the agreed location and a "Done when" check.

## Not included
These open tasks are waiting on John doing something, not on a decision, so they have no brief: "Read the Android crash log via Wireless debugging", "Install the Godot Windows/Android builds and report back" and "Confirm no blank band on a real tall phone". The twelve biome art tasks are waiting on work being run.
