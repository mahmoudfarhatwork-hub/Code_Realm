# V1 Foundation — Source Audit and First Repair Pass

> **Historical archive audit (2026-12-14).** This document describes the original `Code_Realm_V1.zip` archive, not the current repository. The root Godot 4.8 project, main menu, HUD, lesson UI, assets, persistence, tests, LimboAI integration, and Windows release pipeline were added after this archive review. Do not interpret the historical blockers below as current blockers. For the current state, use [STATUS](../../GAME_DELIVERY/Documentation/STATUS.md), [V1 acceptance](v1-acceptance.md), and [Windows pipeline](../../GAME_DELIVERY/Documentation/V1_FINISH_PIPELINE.md). The latest CI snapshot on 2026-12-20 passed 478 Godot checks and the Windows release-candidate pipeline; physical-device and visual acceptance remain pending.

- **Date:** 2026-12-14
- **Source reviewed:** `Code_Realm_V1.zip` supplied for this task
- **Archive SHA-256:** `9db19884d97968d3796a0b74d94b6aedb042d402af609660af7c6bf205841e3a`
- **Review type:** source and scene-structure review; not a Godot runtime test

## 1. What the supplied archive contained

The archive contained 6 GDScript files, 3 `.tscn` scenes, and 1 lesson JSON file. It did not contain `project.godot`, a main-menu scene, a HUD scene, or a lesson-UI scene. The `assets/` directories were empty.

## 2. Confirmed blockers in the supplied source

| Area | Finding | Impact |
|---|---|---|
| Project boot | No `project.godot` or configured main scene | Godot cannot open the archive as a complete project |
| Main scene | `main.tscn` referenced external resource IDs 2–5 that were not declared | Scene cannot resolve all its dependencies |
| HUD | `hud.gd` expected a `TopBar`, labels, `InteractLabel`, and `LevelUpMessage`, but no HUD scene existed | HUD node paths could not resolve |
| Lessons | `lesson_manager.gd` expected a `LessonUI` hierarchy and buttons, but no lesson UI scene existed | Lesson manager could not initialize its required nodes |
| Menu flow | A menu script existed without a corresponding menu scene; it also looked for a GameManager under the gameplay scene | Start flow and persistence ownership were not wired correctly |
| XP progression | Level-up check used one `if` rather than handling all thresholds crossed by one XP award | Large XP awards could leave the displayed level behind the XP total |
| Lesson reward | Reward protection lived only in the completion list update, while the UI could re-run success handling | Repeated completion feedback/reward flow was not clearly idempotent |
| Code checking | The mock searched for the substring `print` and extracted text heuristically | Comments, malformed expressions, or unrelated code could be misread as valid Python output |
| Save loading | JSON shape and field types were accepted without meaningful validation | Damaged or unexpected saves could populate invalid runtime state |

## 3. First repair pass included in this branch

- Added a complete Godot project entry point and autoloaded `GameManager`.
- Added main-menu, gameplay, HUD, dialogue, lesson UI, player, and NPC scene files with explicit resource paths.
- Added keyboard mappings for WASD movement, E interaction, and Space jump.
- Reworked XP progression to handle multiple level thresholds and made lesson completion idempotent by stable lesson ID.
- Added save schema versioning, type/range checks, and migration of the original unversioned prototype save fields.
- Replaced substring-based lesson checking with a deliberately limited deterministic checker for one simple `print("text")` or `print('text')` statement. It does **not** execute Python.
- Added structural tests for scene resource paths, required project files, and lesson data.

## 4. Validation status — original archive only

The local Python structural test suite and ZIP/UTF-8 checks recorded here apply only to the supplied 2026-12-14 archive. The statement that Godot had not yet been run is historical and no longer describes the current repository. The current verification record is maintained in `GAME_DELIVERY/Documentation/STATUS.md` and `docs/testing/v1-acceptance.md`.

## 5. Deliberate V1 limitations

- The lesson checker is a narrow teaching prototype, not a Python interpreter. The UI and documentation must not imply arbitrary Python execution.
- No backend, accounts, cloud sync, multiplayer, payments, or remote code execution is included.
- No third-party models, textures, audio, or fonts were added.
- Android export and real-device testing remain pending; this branch does not include user-specific SDK paths or signing credentials.

## 6. Next acceptance gates from the original archive review

These were proposed for the original archive and are superseded by the current acceptance checklist in `docs/testing/v1-acceptance.md`.



1. Open and import the project with Godot 4.8 stable; fix all parser, resource, and runtime errors.
2. Run the menu → gameplay → NPC → lesson → correct/incorrect answer journey.
3. Verify XP thresholds, duplicate lesson attempts, save/load, malformed saves, and reset behavior.
4. Verify Arabic text rendering, mixed Arabic/code layout, keyboard focus, and display scaling.
5. Decide and document target platforms; then configure and test exports on the agreed devices.
