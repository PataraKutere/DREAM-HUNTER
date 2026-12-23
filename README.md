# DREAM HUNTER — Endless Hotel + Lost Metro 0.7.0
Native Godot 4 / offline Android ARM64 horizontal first-person dream adventure.
Development build, not a finished game. WASD / mouse / E interact / F freeze /
Space jump on PC; left drag moves, right drag looks and on-screen buttons act on Android.
First five chapters: Reception, Clock Hall, Lost Guest, Broken Floor, Awakening.
Checkpoints save chapter and XP locally. The first Broken Floor anchor also persists across restarts. No runtime network calls.

## Build / test
Fetch CC0 art using `python3 tools/fetch_assets.py` (audio clips are already committed; optional regeneration uses `python3 tools/build_audio.py` with ffmpeg), then
`godot --headless --editor --import --quit` and
`godot --headless --script tests/campaign.gd`. CI exports ARM64 development-certificate-signed
Vulkan Mobile builds only. See assets/LICENSES.md for art provenance.
Actual device FPS, touchscreen usability, sound quality and visual polish are
not validated by headless tests.

## 0.6.0 chapter design
* Reception: register -> room card -> service bell.
* Clock Hall: two moving sensors and independent frozen circuit repairs.
* Lost Guest: letter clue, three symbols, wrong-order recovery without losing the clue.
* Broken Floor: alternating elevations, persistent midpoint anchor and a moving bridge frozen by time power.
* Awakening: three memories, line-of-sight shadow pursuit, and a final frozen clock.
The journal records current-chapter clues and pauses simulation while open.
Doors open physically; interaction requires facing a target within reach and an unobstructed ray.
The ten distinct floorplans remain development environments, not final hotel art.

Automated checks: campaign state and saves, actual parkour traversal, audio lifecycle,
imported visual assets and camera-facing interactions, obstruction and checkpoint restore.

## 0.6.0 expansion
Chapters 6–10: valve pressure sequence, reusable archive keypad (3173), elevated
shaft parkour with saved anchor, freeze-only mirror seals and final echo sequence.
Previous completed 0.4 saves resume at chapter six. Level advances every 200 XP.
New speed and focus upgrades, persisted sensitivity, dynamic joystick, menu,
pause and destructive-new-game confirmation. Tests include 10-chapter completion,
both physical parkour courses, touch tracking, persistence and menu pause.

## 0.6.0 environment pass
Seven additional CC0 glTF model types, worn tile PBR surface and differentiated
light palettes. Movable suitcase/crate rigid bodies can be pushed and freeze
with time. Valves, circuit levers, elevator doors and the shadow have procedural
motion. The mirror room uses an update-once environment reflection, not planar
reflections. Static boxes are batched per material and 8m zone while retaining
collision; imported scenes are cached; shadows are limited to nearest lights.
Graphics presets use 72/88/100% 3D scale, 88% by default; UI stays native.
Actual visual quality and FPS still require device profiling.

## Android audio stability
Godot upstream issue #126555 confirms an Android WAV mixer crash in 4.8, including MT6897.
https://github.com/godotengine/godot/issues/126555
The supplied Android 16 backtrace shows a native audio callback but lacks symbol
names inside Godot; it does not prove the root cause. This release removes
runtime-generated WAV streams and uses imported Ogg assets on persistent players.
Audio can be disabled in-game. An uncleared Android audio session marker disables
audio at the next launch; ordinary force stops may also trigger this safety mode.
Background/focus transitions stop audio and reset motion. These mitigations do
not constitute proof of a native engine fix; POCO testing is still required.

## 15-stage roadmap (provisional)
1. Native project foundation
2. Endless Hotel five-chapter playable vertical slice (development)
3. Hotel visual/audio polish and POCO profiling
4. Character growth and skill tree
5. Dream world 2–3 (20 levels)
6. Dream world 4 (10 levels)
7. Dream world 5 (10 levels)
8. Dream world 6 (10 levels)
9. Dream world 7 (10 levels)
10. Dream world 8 (10 levels)
11. Dream world 9 (10 levels)
12. Dream world 10 (10 levels)
13. Expand hotel to 10 chapters and unify story (100 chapters total)
14. Accessibility, stability, battery and 60–120 FPS optimization
15. End-to-end testing, signing and release

## 0.7.0 Lost Metro (chapters 11–15)
* Last Station: ordered power restoration and freeze-only signal.
* Dark Tunnel: emergency lamps temporarily repel a pursuing shadow; shelter unlocks after both.
* Ghost Train: five collision-enabled wagon roofs and a moving, freezeable wagon bridge; persistent anchor.
* Control Center: route diagram clue, ordered switches and reset on error, freeze-only central signal.
* Endless Line: three memory tickets, pursuing shadow, final frozen driver panel.
Two-world selector resumes the unlocked campaign frontier; completed worlds can be replayed without duplicate XP.
Existing 0.6 completed saves (stage 10) open Lost Metro directly, provided the installed signing certificate permits an in-place update or the save file is otherwise retained.
Three new imported CC0 industrial props, original station architecture and wagon shells.
Current content: 2 of 10 worlds begun and 15 of 100 target chapters; 15-stage roadmap retained.

CI caches the development signing certificate for future builds; it is not production signing and cache eviction can prevent updates. Pre-0.7 test builds used transient certificates.
