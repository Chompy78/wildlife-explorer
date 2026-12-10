# Godot robustness findings (10 Dec 2026)

Source: `godot/tests/robust_test.tscn` (run: `DISPLAY=:77 godot4 --path godot --rendering-driver opengl3 res://tests/robust_test.tscn`).
Result on first run: 379 checks, 156 failed, all traced to the bugs below. Nothing in `godot/scripts` or `godot/autoload` was edited.
Corrupt, truncated, empty and garbage save files, interrupted-write leftovers, missing Data lookups, bad `.dat` assets, the image cache limits and every animal's album/reveal/quiz screen all PASS.

## Bug 1 (real): `GameLogic.migrate` crashes on wrongly typed saved values
A save file that has a valid JSON object but a wrong-typed field throws SCRIPT ERROR in `migrate()`. `Save.load_game()` then returns a broken/null result rather than the default save, so the player could lose progress or hit errors on start. Needs a hand-edited or damaged save, so it is unlikely but real.

Lines in `godot/scripts/game_logic.gd` (as at 10 Dec):
- 68, 69, 70, 71: `bool(p.get(...))` and `bool(lp.get(k, false))`. `bool()` has no constructor for String, Array, Dictionary or null, so `"rareOwlSpotted": "x"`, `"wildCamperUnlocked": []`, quest `"started": "yes"` all crash.
- 77: `area == "forest"` where `area` can be an array, dict, int and so on (`==` between mismatched Variant types is an error in GDScript).
- 78: `p.get("forestLocation") == "Fern Trail"` same problem.
- 83 (biome `saveKey` fields, 15 of them): `loc["name"] == saved` same problem.
- Also line 66/75 pass possibly non-string values to `Array.has`, which is fine, but `str(area)` on 77 is fine too; only the `==` comparisons fail.

Proposed fix: add a helper and use it everywhere.
```gdscript
static func _bool(v) -> bool:
	return v if typeof(v) == TYPE_BOOL else false   # (or: typeof(v) in [TYPE_INT, TYPE_FLOAT] and v != 0)
static func _eq_str(v, s: String) -> bool:
	return typeof(v) == TYPE_STRING and v == s
```
Then `bool(x)` becomes `_bool(x)`, `area == "forest"` becomes `_eq_str(area, "forest")`, `p.get("forestLocation") == "Fern Trail"` becomes `_eq_str(p.get("forestLocation"), "Fern Trail")`, and in the biome loop `ok = ok or _eq_str(saved, loc["name"])`. Guard `save[b["saveKey"]] = saved if ok else ...` stays as is.
Shallow fix: wrap `GameLogic.migrate` in `Save.load_game` (not possible in GDScript; there is no try/catch), so the deeper fix above is the only real one.

## Bug 2 (real, minor): huge photograph counts overflow to a negative number
Line ~95 `counts[id] = int(floor(c))`: a saved count of 9223372036854775807 parses as float 9.22e18, and `int()` overflows to -9223372036854775808. 1e300 also becomes garbage.
Proposed fix: `counts[id] = int(minf(floor(c), 1000000.0))` (any sensible cap) and skip NaN/inf.

## Not bugs, noted
- Unknown keys are dropped by `migrate` (by design); old schema versions (-1 to 17, plus junk versions) all migrate to a valid save.
- A stale half-written `.tmp` file next to a good save does not affect loading, and the next flush replaces it. Note that a complete `.tmp` next to a corrupt save is NOT recovered (load only reads the main file). Optional improvement: if the main file fails to parse and `.tmp` exists, try `.tmp`.
- Image cache never exceeded 40 entries or 48 MiB across all photos.
