# Godot Android crash and freeze audit (static, read-only)

Date: 2026-12-10. Scope: `godot/scripts/*.gd`, `godot/autoload/*.gd`, `project.godot`, `export_presets.cfg`, plus asset sizes.
Method: reading code only. No emulator, no device log, so every finding is an inference from code. Nothing was changed except this file.
Not fully read (time-boxed): `game_logic.gd`, `mini_logic.gd`, `shot_rating.gd`, `biome_screen.gd`, `camper_screen.gd`, `start_screen.gd`, `role_screen.gd`, and the middle of `minigames_screen.gd`. Null-deref risks from missing data were only spot-checked ([VERIFY] there).

## Headline

I found no single obvious native-crash bug. The code is defensive (atomic saves, `is_instance_valid` guards, token checks around awaits). The most likely causes of a phone crash are cumulative memory and GPU pressure: a leak of orphan nodes on every camera tap, a full-size decode for every small icon, many `clip_children` buffers, and a new font per bold label. The real cause needs the device log. Finding 8 is the highest-value next step.

## Ranked findings

### 1. Orphan Button nodes leaked on every camera tap (memory growth, likelihood HIGH for slow-burn crash)
- `scripts/camera_panel.gd:424-427` (`_restyle`). `_style_toggles()` (`:415`) is called from `_tap` (`:554`), `_set_mood`, `_set_zoom` and `setup`.
- `_restyle` does `var s := UI.button("", ...)` just to borrow its StyleBoxes. A `Button` is a `Node`, not ref-counted, and is never added to the tree or freed. Each call leaks one Button plus 5 StyleBoxFlat objects, and there are 6 calls per tap (3 moods and 3 zooms).
- The same pattern is in `scripts/sound_toggle.gd:7-9`: one leaked Button per SoundToggle, and each camera and park screen creates one.
- Why it matters: each tap leaks about 6 nodes and 30 resources. A long session of hundreds of taps grows the heap steadily, which is a plausible slow death on a phone.
- Fix: build the StyleBox directly, with no Button.
  ```gdscript
  # camera_panel.gd
  func _restyle(b: Button, on: bool) -> void:
      var s := UI.button("", "gold" if on else "secondary")
      for state in ["normal", "hover", "pressed"]:
          b.add_theme_stylebox_override(state, s.get_theme_stylebox(state))
      s.free()   # minimal fix: free the throwaway (StyleBoxes stay alive via the references held by b)
  ```
  Same `s.free()` in `sound_toggle.gd` after the loop. Deeper fix: add a `UI.kind_styles(kind)` helper that returns the StyleBoxes without making a Button, and use it from `UI.button`, `_restyle` and `SoundToggle`.
- Confidence: high that the leak exists. Medium that it is large enough to crash within a normal session.

### 2. Small icons decode and hold 640 px textures, and each decode is a full-size JPEG on the main thread (HIGH)
- `autoload/data.gd:81` (`load_photo` defaults `max_side=640`), `:106-130` (`load_asset`), `scripts/ui.gd:347` (`animal_icon` calls `Data.load_photo(key)` with no size, for a 100-110 px icon), `scripts/overlays.gd:221` (journal), `scripts/camera_panel.gd:482` (every animal row).
- Source JPEGs are up to 1254x1254 (6 MB RGBA transient each). Every icon decodes the full image (about 20-50 ms on a phone, unthreaded), then keeps a 640x640 texture (1.6 MB).
- The cache cap of 48 MB / 40 entries only limits what the cache holds. Textures still shown in live TextureRects stay in memory when evicted. So a journal page with 20-30 discovered animals pins about 30-50 MB of icons and stalls the main thread for roughly 1 s while it builds. Reopening it re-decodes after eviction.
- The comment at `data.gd:80` says to pass 256 for icons, but no caller does.
- Fix, small and safe:
  ```gdscript
  # ui.gd animal_icon
  var t := Data.load_photo("%s-%d" % [animal["id"], variant], 256)
  ```
  The `Data.load_photo(key)` default can stay 640 for the reveal. Ideal: also cache a 256 version, and decode off-thread or once per session.
- Confidence: high on memory and jank. Medium that it alone crashes.

### 3. Four to five `clip_children = CLIP_CHILDREN_AND_DRAW` containers per screen on the Compatibility (GLES3) renderer (MEDIUM-HIGH for GPU hang, driver crash or black or flickering UI)
- `scripts/park_screen.gd:87` (map frame), `scripts/overlays.gd:20` (reveal photo), `:296` (album slots, up to 5), `scripts/ui.gd:357` (every animal icon, in a list that can hold 30+ cards).
- On GL Compatibility, each clip group forces an offscreen back-buffer copy of the screen area. Many of them, nested under modals with `z_index=50`, are expensive and are a known source of driver bugs on some Mali and Adreno parts (Pixel 9 uses a Mali GPU). [VERIFY] the exact Godot 4.7 behaviour on Compatibility. Clip-children support there is relatively recent.
- This is also a candidate for "tapping a park location did nothing": rendering problems can hide a map that is actually responding. The park map (`:87`) is a clip group that sits directly under the pins' parent.
- Fix, deeper: drop `clip_children`. For rounded images, use a `StyleBoxFlat` with `corner_radius` on a `PanelContainer` and let the `TextureRect` be square (cover mode, `clip_contents = true` on the container), or bake rounded corners into a tiny shader on the TextureRect. Shallow: remove it only on the icon list (`ui.gd:357`), which is the highest-count use.
- Confidence: medium. Needs a device test with it toggled off.

### 4. A new FontFile (font file read from disk, own glyph cache) for every bold label (MEDIUM-HIGH, memory and main-thread stalls)
- `scripts/ui.gd:121-123` (`label(..., bold=true)` calls `bold_font()`), `:93-96` (`bold_font` runs `FontFile.load_dynamic_font("res://fonts/Quicksand-Bold.ttf")` each time).
- Every heading, eyebrow and bold label re-reads a 96 KB TTF from the APK and builds its own font cache (glyph atlas textures). A journal list or a modal with 30 bold labels means 30 font objects and 30 atlases, each rasterised separately. Screens are rebuilt on every `_render()`.
- Side effect: these fonts have no emoji fallback (the theme font does, `ui.gd:84-85`), so emoji in bold labels may render as missing glyphs.
- Fix, small and safe:
  ```gdscript
  static var _bold: FontFile
  static func bold_font() -> Font:
      if _bold == null:
          _bold = FontFile.new()
          _bold.load_dynamic_font("res://fonts/Quicksand-Bold.ttf")
          var emoji := FontFile.new()
          emoji.load_dynamic_font("res://fonts/NotoColorEmoji.ttf")
          _bold.fallbacks = [emoji]
  	return _bold
  ```
  Better still: share the theme's own `bold` font, and the same emoji FontFile instance across both fonts (`make_theme` currently makes one emoji FontFile for the theme only).
- Also: `NotoColorEmoji.ttf` is 11 MB and is read fully into memory at startup (`ui.gd:82`). That is acceptable once, but it is a memory floor. [VERIFY] whether a subset font of the roughly 60 emoji actually used would cut load time and RAM.
- Confidence: high that it happens. Medium on severity.

### 5. Per-frame redraw churn in the camera panel (MEDIUM, heat and jank rather than a crash)
- `scripts/camera_panel.gd:527-538` (`_process`), `scripts/focus_track.gd:613-627` (`_draw`).
- Every visible target gets `set_state` each frame. That calls `queue_redraw`, and `_draw` allocates two new `StyleBoxFlat` and runs rounded-rect tessellation every frame, for each track, at 60 fps. Also, the shutter style swaps (`add_theme_stylebox_override` with a fresh `UI.box`) each time `great` flips, which triggers a theme-change relayout.
- The whole game also runs at an uncapped 60 fps idle (`project.godot` `run/max_fps=60`, no low-processor mode), which adds heat on a phone.
- Fix: cache the two StyleBoxes as members in `FocusTrack` and update only the `Rect2`s. Cache two shutter StyleBoxes in `CameraPanel` and swap between them. Consider `application/run/low_processor_mode=true` for menu screens.
- Confidence: high on cost, low on crash.

### 6. Modal "fit" coroutines fan out and touch freed hosts (LOW-MEDIUM)
- `scripts/ui.gd:421-431`. `body.minimum_size_changed.connect(func(): fit.call())` starts a new two-frame `await` coroutine every time the body's minimum size changes, which happens for each child added or removed in a journal list. A journal page with 30 entries can queue dozens of coroutines per frame, all resuming together.
- `fit` calls `host.get_tree()` before checking `host` is valid or in the tree. If a modal is opened and the screen swaps away in the same frame (for example from a callback), `host.get_tree()` returns null and the await errors (a script error, not a hard crash).
- Fix: keep one `pending` flag and skip if set.
  ```gdscript
  var pending := false
  var fit := func():
      if pending or not is_instance_valid(sc) or not sc.is_inside_tree():
          return
      pending = true
      await sc.get_tree().process_frame
      await sc.get_tree().process_frame
      pending = false
      if not is_instance_valid(sc):
          return
      ...
  ```
- Confidence: medium.

### 7. Crash self-report has blind spots, so it may not catch the real fault (MEDIUM, diagnosis)
- `autoload/diag.gd:102-111`. The running flag is removed on `PAUSED` and `FOCUS_OUT`, and re-armed on `RESUMED` or `FOCUS_IN`. So a crash or low-memory kill while the app is in the background is reported as "clean". A crash in the first moments after focus returns can also race.
- A native crash (GL driver, out-of-memory kill) writes no GDScript trace. The log tail would show only the last normal lines. [VERIFY] whether Godot's Android crash handler writes the backtrace to `user://logs/`, or only to logcat.
- The Diag crumbs (`diag.gd:90`) are rewritten as a whole file on each call (up to 200 lines). Cheap, but it does synchronous I/O on screen swaps.
- Suggested additions: in the crash report, record `OS.get_memory_info()` and `Performance.get_monitor(Performance.MEMORY_STATIC)`, `Performance.OBJECT_ORPHAN_NODE_COUNT` and `Performance.RENDER_TEXTURE_MEM_USED` on every crumb. That would show immediately whether findings 1, 2 and 4 are the cause. Also use `OS.get_memory_info()` on `NOTIFICATION_APPLICATION_PAUSED` and on `NOTIFICATION_OS_MEMORY_WARNING` (Android), and write a "low memory" crumb so a memory kill is distinguishable from a crash.
- Confidence: high on the blind spot. Fix is cheap and gives the missing evidence.

### 8. Get the real log (not a code finding, but the highest-value action)
- John's Pixel can produce a bug report or `adb logcat` without an emulator: Developer options > Bug report, or a wireless adb session from this server over Tailscale. The Godot log on a crash usually contains the exact GL, out-of-memory or script error. Ask John before doing anything on the phone.

### 9. "Tapping a park location did nothing" (hypotheses, low-to-medium)
- `scripts/park_screen.gd:390-399` (`_go`) silently returns if `Data.park_location()` finds nothing, and for a hidden location other than an undiscovered Whisper Grove it shows a message and does nothing else. For `status == "hidden"` any location other than Whisper Grove would also hit that message path. [VERIFY] with the data in `game_data.json`.
- `:367` indexes `Data.park_map_coordinates[loc["name"]]` directly. A missing key aborts `_build_map` midway with a script error, leaving a partly built screen (some pins missing, no handlers). Use `.get(name, {"top": "50%", "left": "50%"})`.
- The pin buttons use `action_mode = PRESS` inside a `ScrollContainer` (`scroll_deadzone = 30`). Dragging a finger over a pin scrolls instead of firing, and a modal left open (z_index 50 overlay, full-rect, MOUSE_FILTER_STOP by default for `Control`) would swallow all taps. [VERIFY] that an overlay is never left behind: `close` only frees it if `is_instance_valid(overlay)`, and `photo_reveal` can open a second modal while the first is still open (`handle_photo` plus `habitat_quiz`, `park_screen.gd:467`).
- Confidence: low. Needs the log.

### 10. Lower-priority items (checked, looked fine or minor)
- Audio (`autoload/sfx.gd`): the ambient bed is 8 s at 8 kHz (64,000 samples, about 128 KB), built once per habitat on a worker thread, with call_deferred hand-off and `wait_to_finish` in `_exit_tree`. Effects are under 1 s, built on the main thread on first use. Cost is small, and no node is touched off-thread. Only risk: if the app is killed mid-build (not a crash).
- Save (`autoload/save.gd`): atomic write via tmp then rename, flush on pause, focus-out and go-back, load validated by `GameLogic.migrate`. `user://` is correct on Android. The `WM_CLOSE_REQUEST` handler quits directly, which is fine. No issue found.
- Resource paths: all assets load through `FileAccess` on `res://assets/*.dat`, which works inside an APK/PCK. There is no `DirAccess` on `res://`. `export_presets.cfg` has `include_filter="data/*, assets/*"`, which correctly packs the `.dat` and JSON files that are not Godot resources. The only `DirAccess` use is `Diag._newest_log` on `user://logs`, which is fine. No issue found.
- Image sizes: largest source is 1536x1024, well under the 4096 GL limit. `ImageTexture` is created without mipmaps. Decode resizes to at most 640-720 px. No issue.
- Shader (`shaders/blur.gdshader`): a 25-tap blur on one picture, GLES3-safe (`TEXTURE_PIXEL_SIZE`, constant loop bounds). Loaded with `load()` on every reveal. Low risk.
- Tweens and timers: one flash tween bound to its own ColorRect (`camera_panel.gd:570`), and the minigame timers use `get_tree().create_timer` with `is_instance_valid` and token guards. These are the correct patterns. The `Save` timer is a child of the autoload. No freed-object use found.
- Threads: only one (`Sfx`), as above. `Diag` states it uses none.
- Signals: `Sfx.mute_changed` and `get_viewport().size_changed` are connected to methods or lambdas on nodes. Godot disconnects method Callables on free, but the lambda at `ui.gd:431` and `park_screen.gd:347` capture nodes, so they should stay valid for the lifetime of the emitter. Low risk.
- Project settings: portrait, `canvas_items` stretch, `expand` aspect, `keep_screen_on`, ETC2/ASTC import on, GL Compatibility on mobile: all appropriate. `config/features` says `4.4` while the engine is 4.7.1, which is harmless. The Android preset exports arm64 only, no gradle build, `immersive_mode=true`. [VERIFY] that a release keystore is configured in the editor settings, since `package/signed=true` and no keystore is named in the preset (not a crash cause).
- Display: the window uses `window_width_override` and `window_height_override`, desktop only. The Pixel 9 Pro XL aspect (about 20:9) is handled by `expand` plus the safe-area padding in `screen.gd`, which clamps to 12% so a bad reading cannot eat the screen.

## Suggested order of work
1. Add memory and orphan-node numbers to Diag crumbs and a low-memory crumb (finding 7). Cheap and gives evidence.
2. Fix finding 1 (leak), finding 2 (icon size 256) and finding 4 (shared bold font). Each is a few lines and low risk.
3. Test with `clip_children` removed from the icon list, then from the rest (finding 3).
4. Cache the StyleBoxes in `FocusTrack` and `CameraPanel` (finding 5), and debounce `fit` (finding 6).
5. Get a real device log (finding 8).
