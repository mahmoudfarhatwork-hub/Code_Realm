# Changelog

Notable repository changes are recorded here. Entries describe repository changes, not shipped game releases.

## Unreleased

### Compact root V1 project
- Added the Godot 4.8 V1 project structure with Compatibility renderer baseline.
- Added title/menu, gameplay, player, NPC, HUD, lesson UI, pause, and settings flows.
- Added a three-lesson bilingual starter path, prerequisite checks, XP progression, achievements, and local save recovery.
- Replaced heuristic lesson matching with a constrained deterministic parser; arbitrary Python execution is not implemented.
- Added Python structure tests, Godot logic/persistence tests, and root V1 acceptance documentation.

### Larger 3D game prototype
- Added the Godot 4.8 playable foundation under GAME_DELIVERY/Game_Project.
- Added ten realm environment/mentor definitions, third-person movement, shared hub, NPC/enemy prototypes, LimboAI behavior integration, tile-order lessons, local progression, UI, audio, and procedural rigid-part character visuals.
- Preserved original source asset archives and GLB models; generated runtime rigs remain separate from source models.
- Added Windows provisioning, integrity, manifest, packaging, export, installer, launch, and uninstall tooling.

### Repository integration and quality
- Added unified validation for both independent Godot project roots, delivery tooling, source assets, repository contracts, and Windows release-candidate packaging.
- Added deterministic artifact/package integrity checks and negative tests for corrupted archives, manifest/path errors, repository drift, and missing runtime dependencies.
- Documented current implementation boundaries, V1/V2 platform scope, remaining manual acceptance, and future secure Python runtime/workbench requirements.

## Earlier blueprint initialization
- Initialized the Code Realm project README.
- Added the initial product, game-design, curriculum, specialization, world, technical, security, UX, monetization, testing, and production blueprints.
- Recorded Godot as the current engine direction.
