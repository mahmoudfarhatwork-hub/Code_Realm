# V1 Code Review and Dependency Order

> **Historical review snapshot (2026-12-15).** This audit describes the earlier `implementation/v1-foundation-pass-1` source and is not a current defect list. Its save, scene-wiring, and missing-test findings were subsequently superseded by the unified Godot 4.8 project and later implementation. Current implementation status and acceptance evidence are maintained in [STATUS](../../GAME_DELIVERY/Documentation/STATUS.md), [V1 acceptance](v1-acceptance.md), and [Windows pipeline](../../GAME_DELIVERY/Documentation/V1_FINISH_PIPELINE.md). Latest CI on 2026-12-20 passed 478 Godot checks and the Windows V1 release-candidate pipeline; physical Windows and visual acceptance remain pending.

- Review date: 2026-12-15
- Reviewed branch: `implementation/v1-foundation-pass-1`
- Review basis: current GitHub branch source and the supplied `Code_Realm_V1.zip`
- Review type: static source/scene review. No Godot runtime execution is claimed.

## 1. Roadmap decision

PR #2, the V1–V5 release-map update, was reviewed and merged into `main`. It keeps V1 focused on one playable learning loop and defers real Python execution to V3.

One documentation mismatch remains for a later small roadmap edit: Phase 2 mentions a short quest chain and portfolio artifact, while the detailed V1 functional scope does not explicitly include either. Decide whether those are V1 acceptance items or explicitly defer them to V2. The V1 functional-scope list also names pause/settings and result interfaces, but the V1 acceptance checklist does not test those screens explicitly.

## 2. What currently exists on the V1 branch

- Godot project entry point and input map.
- Main menu and gameplay scenes.
- Player scene/script, NPC/dialogue scene/script, HUD scene/script, lesson UI scene, and lesson manager.
- One JSON lesson.
- One autoloaded GameManager containing player state, XP/level rules, save/load, and UI input-lock state.
- A structural Python test file and a source-audit document.

The current implementation is a foundation, not a completed V1 release.

## 3. Findings in the current code

### Release-blocking or high-priority

1. **Save reliability is not complete.** The save is written directly to the final file rather than through a recoverable write/backup strategy. Callers do not consistently act on `save_game()` failure, so the UI can report success while progress was not safely persisted.
2. **Save validation is incomplete.** The loader checks basic types, but it does not enforce sensible bounds for player names, XP, or completion IDs. A stored level can be higher than the level justified by XP because the level is trusted from the save and only incremented when needed.
3. **Save behavior has no focused automated tests.** Missing file, corrupt JSON, unsupported version, legacy migration, malformed fields, repeated lesson completion, reset, and failed writes need explicit tests.
4. **Lesson schema validation is incomplete.** `schema_version` is not checked, required fields are only partly validated, and the validator is embedded in `lesson_manager.gd`. There are no focused tests for valid/invalid code cases.
5. **Scene-to-script coupling is brittle.** Player code finds HUD by the root path `HUD`; NPC code looks up `LessonManager` by a string path; the player recognizes a hard-coded `npc` group. These conventions must be defined and tested or replaced with signals/interfaces before more scenes are added.
6. **Input lock ownership is global and singular.** `GameManager.controls_locked` can be unlocked by one UI flow while another UI layer still needs the lock. V1 currently has few UI layers, but pause/dialogue/lesson transitions will expose this.

### V1 scope still missing or incomplete

- Pause menu and settings interface.
- Explicit lesson result/completion screen and a reliable path back to gameplay.
- A named spawn point (the player currently starts from a hard-coded transform).
- A minimal designed starter area beyond a flat plane and primitive capsules.
- Arabic font and RTL/mixed-direction verification on the actual target device; code content should remain LTR.
- Basic audio feedback if it remains in the V1 scope.
- Save/resume, bad-save recovery, lesson retry, duplicate reward, and multi-level XP integration tests.
- Godot import/parser/runtime test and a documented end-to-end smoke test.
- Export configuration and real-device testing for the agreed target platform. Android remains conditional until the V1 platform target is explicitly confirmed.

The current single-statement lesson checker is intentionally **not** a Python interpreter. That is acceptable only while the UI, documentation, and acceptance tests clearly describe it as constrained deterministic practice. Real Python execution remains outside V1.

## 4. Dependency-ordered implementation plan

The order below is a dependency order, not a preferred folder layout. Do not create placeholder files just to match a tree. Add a file only when its responsibility is real.

### Layer 0 — Contracts and names; no project-code dependencies

1. Freeze the V1 acceptance contract: target platform, lesson JSON fields/version, save JSON fields/version, XP/level formula, completion semantics, input-action names, player/NPC interaction contract, and UI state transitions.
2. Keep `data/lessons/lesson_01.json` as content data and validate it against that contract.
3. Define stable identifiers before wiring scenes: lesson IDs such as `lesson_01`; input actions; interaction group/interface; save-version number; signal meanings.
4. Add/import the chosen Arabic font and any standalone placeholder assets. These assets do not depend on gameplay scripts.

### Layer 1 — Pure rules; no scenes, autoloads, or UI

5. Add `scripts/progression_rules.gd`: pure XP-to-level calculations. It receives values and returns results; it must not read UI nodes or save files.
6. Add `scripts/lesson_validator.gd`: pure validation of the V1 allowed answer format. It receives source text and lesson expectations and returns a structured result; it must not read scene nodes or award XP.
7. Add focused tests for both rule files. Test level boundaries/multiple thresholds and valid, invalid, malformed, and unsupported lesson-answer cases.

### Layer 2 — Persistence and content loading

8. Add `scripts/save_manager.gd` using the frozen save schema: version checks, bounded validation, legacy migration, corrupt-save recovery, safe write/backup behavior, and explicit success/failure results.
9. Add save-manager tests before connecting it to gameplay.
10. Add `scripts/lesson_catalog.gd` (or an equivalently small loader) to load JSON, enforce the lesson schema/version, reject duplicate IDs, and expose validated lesson data.
11. Add catalog tests using the actual lesson JSON plus invalid fixtures.

### Layer 3 — Single source of game state

12. Refactor the existing `scripts/game_manager.gd` to own only player/session state and coordinate the progression rules and save manager. Preserve one authoritative XP value and one authoritative completed-lesson set.
13. Make level derived from XP or validate the XP/level invariant on every load. Do not allow a save to grant a level unsupported by its XP.
14. Define explicit state-change signals and make save failures visible to the caller/UI.
15. Test state transitions, multi-level awards, duplicate completion, reset, reload, and save failure.

### Layer 4 — Lesson flow and presentation components

16. Finish `scenes/lesson_ui.tscn` and add a result/completion state or scene.
17. Refactor `scripts/lesson_manager.gd` to depend on the lesson catalog, lesson validator, GameManager, and the lesson/result UI. Keep XP awarding in one authoritative completion operation.
18. Test opening, closing, retrying, correct/incorrect answers, hints, already-completed lessons, and control restoration.
19. Finish `scenes/hud.tscn` / `scripts/hud.gd` against the GameManager's documented signals; test reset and multi-level feedback.
20. Finish NPC dialogue UI and interaction behavior. Prefer a signal such as `lesson_requested(lesson_id)` over looking up `LessonManager` by a hard-coded path.

### Layer 5 — Player and world integration

21. Finalize the player interaction contract and input-action names.
22. Finish `scripts/player.gd` and `scenes/player.tscn`; verify camera, raycast, floor collision, movement, jump, and focus/mouse behavior.
23. Finish `scripts/npc.gd` and `scenes/npc.tscn` against the interaction contract and dialogue UI.
24. Add a named spawn marker and compose the starter world in `scenes/main.tscn` from the completed player, NPC, HUD, lesson system, and world geometry.
25. Add the pause menu/settings flow only after the global input and UI-lock policy is defined.

### Layer 6 — Application entry and release verification

26. Finish `scripts/main_menu.gd` and `scenes/main_menu.tscn` against the authoritative player state and the tested world scene.
27. Verify `project.godot` points to the real main menu, autoload, and exact input actions. The file exists already; this is the final integration verification, not a reason to create another project file.
28. Run Godot editor import/headless parse, then execute the complete flow: launch → menu → world → movement → mentor → lesson → wrong answer → correct answer → result → close/reopen → progress restored.
29. Test Arabic font shaping, RTL prose, LTR code, keyboard focus, display scaling, pause/resume, audio, and recovery from malformed saves.
30. Export and test on the agreed target platform; record the exact engine/build/export-template versions and device results.
31. Only then close V1 acceptance items and tag `v1.0.0`.

## 5. Naming and collision rules

Do not reserve every ordinary variable name across the whole repository. Local variables are scoped to their script/function, and node names are scoped to their parent scene.

The names that do need project-wide discipline are:

- Global `class_name` identifiers.
- Autoload singleton names (the current `GameManager` is already one).
- Input actions.
- Scene-tree group names.
- Stable lesson/world/quest IDs and save-schema fields.
- Resource paths and externally referenced signal/API contracts.

Keep the current `GameManager` autoload name stable during this repair pass; do not create a `class_name GameManager` class that collides with it. For new reusable global classes, use a Code Realm-specific prefix such as `CRProgressionRules`, `CRLessonValidator`, `CRSaveManager`, and `CRLessonCatalog`. Avoid generic global names such as `Utils`, `Data`, or `Manager`.

## 6. Verification status — historical snapshot

The bullets below describe only the source snapshot reviewed on 2026-12-15 and must not be used as the current repository status. The current unified project has since been imported, parsed, tested, exported, installed, launched, and uninstalled successfully in GitHub Actions. The latest verified head is recorded in `GAME_DELIVERY/Documentation/STATUS.md` and `docs/testing/v1-acceptance.md`. Physical-device playthrough, clean-profile/manual save recovery, accessibility/performance review, and asset-license sign-off remain outstanding.
