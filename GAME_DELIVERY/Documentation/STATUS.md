# Verified development status

**Stage:** early playable foundation / prototype. This is not a complete game, not production-ready, and not a final V1 release.

## Release decision

- **V1 target: Windows desktop only.** Keyboard/mouse controls, Windows export, local save, Windows performance and clean-machine acceptance.
- **V2 target: Android and iOS.** Mobile touch controls, responsive mobile UI, lifecycle handling, mobile performance, and platform export are deferred until V1 is accepted.
- V1 code should keep gameplay input behind Godot InputMap actions and avoid unnecessary desktop-only assumptions. This is preparation for V2, not a claim that the current project is mobile-ready.

## Repository and engine

- Repository: `https://github.com/mahmoudfarhatwork-hub/Code_Realm`.
- Development integration branch: `development/full-game`.
- This repair branch: `fix/v1-desktop-foundation`.
- Engine used in the previous local test report: Godot `4.8.stable.official.6b1d9928d`.
- Renderer: Godot Compatibility renderer.
- **V1 AI framework: LimboAI v1.9.0**, targeting Godot 4.8. Enemy BehaviorTrees select attack/chase/idle actions; NPCs use a wander tree. Godot `NavigationAgent3D` remains the pathfinding layer. The `.gdextension` is auto-discovered by Godot; no `ExtensionBootstrap` autoload is needed.
- The Windows editor and release DLLs are provisioned by `Development_Tools/prepare_limboai_windows.ps1` from the official Godot 4.8 release archive. The script pins and verifies SHA-256 `c518d61e2d9e4e8a1224eb2f92181af6ad3f4f407948db5b584e9c1cc435da53`. The DLLs are not currently committed in the reviewed tree; each invocation of the dependency setup/test script needs internet access so the local DLLs can be compared with the pinned official release archive.

## Implemented prototype scope

- Main menu, HUD, world atlas, lesson UI, settings, onboarding, Arabic/English resource files, and accessibility preferences.
- Third-person physics player, camera, keyboard movement, jump, interaction, realm portals, and ten imported realm model assets.
- Ten curriculum entries and deterministic ordered-token puzzles. These compare submitted instruction tokens; they do not execute Python, run arbitrary code, or provide a full code editor.
- Local JSON progression containing current/unlocked worlds, completed worlds, stars, gems, inventory, language, display preferences, audio preference, and tutorial state.
- Navigation mesh and `NavigationAgent3D` path queries; LimboAI BehaviorTrees for NPC wandering and enemy attack/chase/idle decisions; a pushable rigid-body prop, pickups, and audio cues.
- One static supplied enemy visual per realm with a LimboAI attack/chase/idle BehaviorTree, Godot navigation pathfinding, player health, and cooldown-based contact damage. This remains a basic encounter prototype, not a finished combat system.
- Procedural rigid-part runtime rigs and a small Idle/Walk/Talk/Celebrate animation state machine. These are visual approximations and are not professional weighted character rigs.
- Supplied GLB files remain preserved as static source assets.

## Known limitations

- Ten realm environment models currently appear in a shared hub-style scene. They are not yet ten distinct, authored, independently playable levels.
- The curriculum is ten introductory tile-order challenges, not the complete Python course or a code execution environment.
- NPC behaviors are simple and mostly shared. Role-specific schedules, dialogue, quests, and mentor teaching flows remain incomplete.
- The enemy behavior is a basic chase/contact-damage prototype; combat, encounter design, death/recovery, and balancing remain incomplete.
- Current auto-rigging attaches segmented meshes rigidly to generated bones. It does not generate skin weights, natural deformation, production motion capture, or true facial morph targets.
- Facial expressions manipulate separately named mesh parts. Lip sync/visemes are unsupported for the supplied source models that lack a compatible jaw or morph targets.
- Windows V1 export, installer, controller remapping, full keyboard/mouse UX, accessibility review, and clean-machine acceptance remain outstanding.
- Android/iOS builds and touch interaction are explicitly V2, not V1.
- No backend, online account service, cloud save, payment system, or isolated Python runner is implemented.
- Asset redistribution rights need review against original source licenses before public/commercial release.

## Test evidence and reproducibility

The previous local test report stated 81 checks passed and one LimboAI load assertion failed. The source test runner in this repair branch replaces that obsolete assertion with checks for LimboAI native class registration, generated enemy/NPC trees, and live `BTPlayer` attachment.

Important limitation: the previous `.log` files were excluded by Git ignore rules and were not present in the reviewed Git tree. Therefore, the earlier 81/1 result is a historical local report, not independently reproducible from a clean GitHub clone.

After the current LimboAI and save-validation changes, the updated test runner still requires execution with Godot 4.8 on Windows. No new test pass count is claimed until the dependency is provisioned and the run is performed. Use `Development_Tools/run_v1_windows_checks.ps1`; it downloads and SHA-256 verifies the pinned archive, compares both installed DLLs with the extracted official binaries, validates the Godot 4.8 version, imports the project, and runs the integration test harness.

## Delivery status

Not yet delivered:
- Verified Windows EXE.
- Windows installer.
- Clean-clone import and runtime evidence.
- Final delivery ZIP generated from committed source.
- Verified final manifest matching every file in the clean checkout.
- V1 acceptance sign-off.

The V2 mobile milestone must not block or be mixed into the Windows V1 release.
