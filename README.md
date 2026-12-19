# Code Realm

**Learn to Code. Build Your World.**

Code Realm is an Arabic-first 3D educational adventure that teaches programming through exploration, guided lessons, challenges, and projects.

> **Current status:** Early playable foundation / prototype. The Godot 4.8 project is in `GAME_DELIVERY/Game_Project`. It includes a shared realm hub, ten realm environment models, a third-person player, mentor/NPC prototypes, LimboAI-driven enemy attack/chase/idle behavior, tile-order lessons, local progression, UI, audio, and procedural rigid-part animation. It is not a complete game or a production release. See [the verified status](GAME_DELIVERY/Documentation/STATUS.md).

## Release scope

| Release | Target | Scope |
|---|---|---|
| **V1** | **Windows desktop only** | First complete playable release for keyboard/mouse; Windows export, installation, local save, and desktop QA. |
| **V2** | **Android and iOS** | Mobile adaptation after V1 acceptance: touch controls, responsive UI, mobile performance, device lifecycle, mobile saves, and Android/iOS exports. |

V1 is not required to ship Android or iOS builds. The code should use platform-neutral gameplay actions and avoid unnecessary desktop-only coupling so V2 can reuse the game logic. Mobile controls, mobile layouts, mobile export presets, and store packaging are explicitly V2 work.

## Product direction

| Area | Direction |
|---|---|
| Genre | Educational RPG, adventure, exploration, puzzles |
| Visual direction | Stylized 3D |
| Learning language | Arabic-first explanations and UI; original programming identifiers remain in their native form |
| First programming language | Python |
| Engine | Godot 4.8 |
| V1 connectivity | Offline/local-first prototype; no live account or backend service is claimed |
| V1 platform | Windows desktop |
| V2 platform | Android and iOS |
| Initial development constraint | Prefer free/open-source tools and defer paid infrastructure until justified |

## The ten learning realms

1. **Foundations & Logic** — computational thinking, algorithms, problem solving, and core programming concepts.
2. **Programming Languages** — Python first, followed by carefully sequenced language paths.
3. **Web Kingdom** — HTML, CSS, JavaScript/TypeScript, frontend, backend, APIs, and full-stack products.
4. **Mobile City** — mobile development, app architecture, device capabilities, and deployment.
5. **Desktop Empire** — desktop applications, CLI tools, operating-system integration, and developer utilities.
6. **Automation Frontier** — scripts, bots, workflows, and service integrations.
7. **Gamecraft Realms** — 2D/3D gameplay, game architecture, physics, tools, and production.
8. **Data & AI Lands** — SQL, data engineering, analytics, machine learning, and responsible AI.
9. **Systems & Infrastructure** — Linux, networking, cloud concepts, containers, CI/CD, and operations.
10. **Software Engineering Citadel** — architecture, testing, security, performance, collaboration, and maintainability.

Each realm is intended to contain authored regions, missions, challenges, projects, mastery checks, and optional advanced branches. In the current prototype, the ten models are loaded into a shared hub-style play space; they are not yet ten complete independent levels.

## Core design principles

- **Build real things:** major learning segments should lead to a working artifact or explainable skill.
- **Teach understanding:** explain why a solution works, not only what to type.
- **Progressive challenge:** use hints, feedback, debugging, and mastery checks instead of answer-copying.
- **Accessible Arabic-first learning:** clear Arabic instruction with consistent English technical terms.
- **Honest mastery:** distinguish exposure, practice, independent implementation, and verified mastery.
- **Safe by design:** future learner-code execution must use isolated workers, never the trusted game process.
- **Evidence over claims:** a feature is complete only after documented tests and acceptance checks pass.

## Repository map

```text
.
├── README.md
├── PROJECT_RULES.md
├── CONTRIBUTING.md
├── ROADMAP.md
├── CHANGELOG.md
├── .gitignore
├── .gitattributes
├── docs/
└── GAME_DELIVERY/
    ├── Game_Project/
    ├── Original_Assets/
    ├── Development_Tools/
    ├── Documentation/
    └── Build_Reports/
```

## Development approach

The current implementation is a prototype, not the complete product. The delivery sequence is:

1. Make the Windows V1 project reproducible from a clean Git clone.
2. Stabilize core gameplay, save data, UI, input, and automated tests.
3. Replace prototype animation/rigging with verified production assets and animation clips.
4. Build ten authored, distinct realm experiences and a complete Python learning path.
5. Complete Windows export, installer, clean-machine testing, and V1 acceptance.
6. Begin mobile-specific controls, layouts, performance work, and Android/iOS packaging for V2.

## Technology direction

- **Game engine:** Godot 4.8.
- **Game scripting:** GDScript.
- **V1 renderer:** Compatibility renderer, subject to Windows performance validation.
- **AI in V1:** LimboAI 1.9.0 BehaviorTrees for NPC/enemy decision logic; Godot NavigationAgent3D for pathfinding. The Windows GDExtension DLLs are downloaded from the official release and SHA-256 verified by the setup script on each provisioning/check run.
- **Future code evaluation:** isolated, ephemeral execution workers with strict resource, filesystem, network, and time limits.
- **Quality:** automated tests plus manual gameplay, accessibility, performance, security, and learning-outcome reviews.

No credentials, API keys, private learner data, or production secrets belong in this repository.

## Windows V1 setup and checks

Use Godot 4.8.x on Windows x86_64. For opening the editor without running the full test suite, provision LimboAI from the pinned official release:

```powershell
powershell -ExecutionPolicy Bypass -File .\GAME_DELIVERY\Development_Tools\prepare_limboai_windows.ps1
```

For full automated validation, run only the combined check script below; it invokes the same dependency setup itself, so there is no need to run the setup command first:

```powershell
powershell -ExecutionPolicy Bypass -File .\GAME_DELIVERY\Development_Tools\run_v1_windows_checks.ps1 -GodotConsolePath "C:\PATH\TO\Godot_v4.8-stable_win64_console.exe"
```

Both scripts download the pinned official archive and compare the installed DLL hashes, so each invocation requires internet access. The combined check then imports the project and runs the headless test harness. It does not replace visual playtesting or clean-machine installer acceptance.

Before packaging, stage both provisioned LimboAI DLLs explicitly:

```powershell
git add GAME_DELIVERY/Game_Project/addons/limboai/bin/liblimboai.windows.editor.x86_64.dll
git add GAME_DELIVERY/Game_Project/addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll
```

The delivery verifier rejects a Windows package if either DLL, its `.gdextension` mapping, or the pinned `v1.9.0` version is missing from the Git index and manifest.

## Getting involved

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [PROJECT_RULES.md](PROJECT_RULES.md) before making changes. Important architecture, curriculum, safety, platform, and release decisions should be documented.

## Current limitations

- The current project is an early playable foundation, not a complete game.
- Current lessons are deterministic instruction-tile puzzles; they do not execute Python or provide a full code editor.
- The current ten realm models are presented through a shared hub scene; distinct, authored levels and quests remain to be built.
- Current humanoid rigs are rigid-part visual approximations, not weighted production rigs.
- LimboAI 1.9.0 is the selected V1 AI framework. The integration code is in the project; the Windows native DLLs must be provisioned with the setup script before the project is opened. Runtime tests have not yet been rerun against the provisioned DLLs.
- No backend, account service, payment, cloud save, or isolated code runner is implemented.
- No Windows installer or final production build is currently claimed.
- Android/iOS delivery belongs to V2, not V1.

---

**Current branch:** `fix/v1-desktop-foundation` (proposed fixes); integration target: `development/full-game`.  
**Repository:** [mahmoudfarhatwork-hub/Code_Realm](https://github.com/mahmoudfarhatwork-hub/Code_Realm)
