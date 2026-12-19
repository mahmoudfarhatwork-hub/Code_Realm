# Verified development status

**Stage:** playable 3D prototype / Windows release candidate. The automated build is working; the full game and final V1 acceptance are not complete.

## Release boundaries

- **V1:** Windows x86_64 desktop, keyboard/mouse, local save, export and installer.
- **V2:** Android/iOS adaptation, touch controls, responsive mobile UI, lifecycle handling, mobile profiling, and platform export.
- The V1 renderer is Godot Compatibility. The current game is not claimed to be mobile-ready.

## Repository and engine

- Repository: `https://github.com/mahmoudfarhatwork-hub/Code_Realm`.
- Main compact vertical slice: `main` branch, repository-root `project.godot`.
- Larger 3D game: `development/full-game`, `GAME_DELIVERY/Game_Project/project.godot`.
- The two projects are maintained and tested separately by the unified repository workflow.
- Engine baseline: Godot `4.8.stable.official.6b1d9928d`.
- V1 behavior framework: LimboAI v1.9.0. The Windows build provisions the official Godot 4.8 extension package and verifies the pinned SHA-256 and the editor/release DLLs.

## Implemented prototype scope

- Main menu, HUD, world atlas, lesson UI, settings, Arabic/English interface resources, and accessibility preferences.
- Third-person player, camera, keyboard movement, jump, interaction, realm portals, ten environment models, and mentor/NPC models.
- Ten ordered-token lesson entries. The lesson engine validates a constrained learning grammar; it does not run arbitrary Python.
- Local JSON progression with backup recovery, world unlocks, rewards, inventory, language, display preferences, and sound preference.
- Godot NavigationAgent3D pathfinding with LimboAI behavior trees for enemy attack/chase/idle and NPC wandering.
- Basic encounter prototype, pickups, pushable physics prop, and audio cues.
- Procedural rigid-part character rigs and simple animation-state transitions. Source GLBs remain unchanged.

## Automated test evidence

The unified workflow's last successful run before the newly added cross-project contract tests was run **50490881196** (2026-12-19):

| Area | Result |
|---|---:|
| Root `main` Python structure tests | 14 passed |
| Root `main` Godot logic/persistence | 0 failures |
| Root title-screen startup | Passed |
| Root gameplay-scene startup | Passed |
| Delivery-tooling integration tests | 6 passed |
| Windows Godot integration suite | 120 passed, 0 failed |
| Windows import/parser and LimboAI setup | Passed |
| Windows EXE export and headless smoke launch | Passed |
| NSIS Setup build | Passed |
| Silent install, installed-game launch, silent uninstall | Passed |

The unified workflow also verifies ZIP CRCs, GLB v2 parsing, 91 unique source GLB models, delivery-manifest hashes against the Git index, deterministic ZIP packaging, rejection of path traversal, worktree/index drift, missing native DLLs, and generated WAV file structure.

A further cross-project contract suite has been added to check both project roots together: engine/renderer alignment, entry scenes, autoload paths, language resources, V1/V2 release boundaries, asset inventory, and workflow/test entry points. Its newest workflow result must be checked before marking this additional layer accepted.

## Known product limitations

- The ten realm environments currently appear in a shared hub. They are not ten distinct authored playable levels.
- The lessons are introductory deterministic puzzles, not a complete Python course or a general-purpose code editor/runtime.
- The current humanoid auto-rigging is rigid-part attachment, not weighted skeletal skinning, natural deformation, facial morph targets, or production animation.
- NPC behaviors, quest chains, role-specific dialogue, enemy encounters, combat, and balancing are incomplete.
- No online accounts, backend, cloud saves, multiplayer, payment system, or isolated Python execution service are included.
- Android/iOS and touch controls remain V2.
- Asset redistribution rights must be reviewed before public or commercial release.

## Manual acceptance still required

Automated CI does not replace:
- A complete visual playthrough on a physical Windows PC.
- Save/reload testing on a clean Windows user profile.
- Arabic RTL and English LTR review, display scaling, and accessibility checks.
- A minimum-hardware performance and stability test.
- Upgrade-over-existing-install, uninstall, and save-data-retention checks on a clean machine.
- Final asset-license and redistribution review.

No final `v1.0.0` release approval or tag is implied by a passing CI run.
