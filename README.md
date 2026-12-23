# DREAM HUNTER — Endless Hotel 0.1.0
Native Godot 4 / offline Android ARM64 horizontal first-person dream adventure.
Development build, not a finished game. WASD / mouse / E interact / F freeze /
Space jump on PC; left drag moves, right drag looks and on-screen buttons act on Android.
Five chapters: Reception, Clock Hall, Lost Guest, Broken Floor, Awakening.
Checkpoints save chapter and XP locally. No runtime network calls.

## Build / test
Fetch CC0 art using `python3 tools/fetch_assets.py`, then
`godot --headless --editor --import --quit` and
`godot --headless --script tests/campaign.gd`. CI exports ARM64 development-certificate-signed
GLES3 and Vulkan Mobile builds. See assets/LICENSES.md for art provenance.
Actual device FPS, touchscreen usability, sound quality and visual polish are
not validated by headless tests.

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
