# Code Realm Roadmap

This roadmap describes the complete product direction and a risk-managed delivery order. It contains no calendar promises; dates should be estimated only after scope, acceptance criteria, and capacity are understood.

## Guiding rule
The final vision is broad; the first release is intentionally narrow. Do not confuse a vertical slice with the full game, and do not expand the world before the learning loop is proven.

## Phase 0 — Product and repository foundation
**Outputs:** product vision, GDD, curriculum framework, specialization map, world bible, architecture, security plan, monetization principles, QA strategy, decision log, and contribution rules.

**Exit:** core assumptions are agreed; open questions and high-risk items are recorded.

## Phase 1 — Learning prototype
**Outputs:** small Godot scene, navigation, Arabic UI shell, mentor interaction, one Python concept, interactive practice, local content format, deterministic assessment prototype.

**Exit:** a beginner can complete the lesson loop; incorrect answers produce useful feedback and hints.

## Phase 2 — Vertical slice
**Outputs:** one polished starter zone, short quest chain, player movement, interaction, save/resume, lesson progression, code editor workflow, portfolio artifact, and smoke tests.

**Exit:** end-to-end playability, recorded performance/usability results, and no learner code executing in the trusted client process.

## Phase 3 — Secure online foundation
**Outputs:** account lifecycle, authentication, profile, progression persistence, content delivery, backup/restore, monitoring, versioned data contracts.

**Exit:** threat/privacy review, account and progress recovery tests, and documented cost/ownership.

## Phase 4 — Isolated code evaluation
**Outputs:** ephemeral execution workers, queue, resource limits, curated runtimes, test harnesses, audit events, and abuse controls.

**Exit:** security review validates isolation, cleanup, quotas, tenant separation, and failure handling.

## Phase 5 — Realm expansion
**Outputs:** reusable region, quest, lesson, challenge, and project templates; expand the ten realms and add languages based on prerequisites and learner outcomes.

**Exit:** every learning path has reviewed objectives, dependency mapping, assessments, and portfolio projects.

## Phase 6 — Social and multiplayer
**Outputs:** carefully scoped parties, co-op challenges, friends, events, and moderated activities.

**Exit:** privacy, age-appropriate defaults, reporting, blocking, moderation operations, and incident response are tested before broad rollout.

## Phase 7 — Production and global launch
**Outputs:** platform support, localization expansion, payments, support, analytics governance, deployment automation, disaster recovery, and release operations.

**Exit:** production readiness, incident playbooks, service-level targets, accessibility and legal reviews, and capacity/cost model.

## Phase 8 — Continuous improvement
Add and retire curricula, languages, tools, realms, and projects based on evidence. Optimize for learning outcomes rather than session length alone.

## Current status
Phase 1 (Learning Prototype) has an early Godot 4.8 playable foundation in the repository, including a shared hub, player movement, mentor/NPC prototypes, lessons, local progression, and LimboAI-driven prototype behavior. It has not passed a clean, reproducible acceptance run and is not yet a complete vertical slice. No production backend, multiplayer service, or real learner-code execution service is represented as complete.


---

# Release map: V1–V5

The phases above describe the product's delivery sequence. This section maps them to named product releases. The mapping is intentionally conservative: later capabilities are not pulled into V1 just because they appear in the long-term vision.

| Release | Name | Main outcome | Planned status |
|---|---|---|---|
| V1 | Windows Desktop Foundation / Vertical Slice | One complete playable learning loop on Windows PC | In progress; not approved |
| V2 | Mobile Adaptation + Realm Expansion | Android/iOS support, touch UI, then broader regions and lessons | Planned |
| V3 | Real Coding & Advanced Learning | Secure real code evaluation and deeper learning paths | Planned |
| V4 | Connected World | Accounts, social features, and multiplayer | Planned |
| V5 | Learning Ecosystem | AI learning assistant, creator tools, and content platform | Long-term vision |

## Release gates

A release is not complete because its files exist or its code has been written. It is complete only after its acceptance checks pass, its documentation is updated, and a tagged release is prepared.

### V1 — Foundation / Vertical Slice

**Goal:** deliver a small, stable Godot game that proves the core learning loop: start game → enter the first world → move → interact with a mentor → open a lesson → submit an answer → receive feedback/reward → save and resume.

**Target project structure (adapt after inspecting the actual repository):**

```text
Code_Realm/
├── project.godot
├── README.md
├── scenes/
│   ├── main.tscn
│   ├── player.tscn
│   ├── npc.tscn
│   ├── world/
│   │   └── world_01.tscn
│   └── ui/
│       ├── main_menu.tscn
│       ├── hud.tscn
│       ├── dialogue_ui.tscn
│       ├── lesson_ui.tscn
│       ├── pause_menu.tscn
│       └── result_screen.tscn
├── scripts/
│   ├── autoload/
│   │   ├── game_manager.gd
│   │   └── save_manager.gd
│   ├── player/player.gd
│   ├── npc/npc.gd
│   ├── lessons/
│   │   ├── lesson_manager.gd
│   │   └── lesson_validator.gd
│   ├── ui/
│   └── systems/
│       ├── xp_system.gd
│       ├── level_system.gd
│       └── interaction_system.gd
├── assets/
│   ├── models/
│   ├── textures/
│   ├── materials/
│   ├── animations/
│   ├── audio/
│   ├── fonts/
│   └── icons/
├── data/
│   ├── lessons/
│   ├── dialogues/
│   └── worlds/
├── tests/
└── docs/
```

This is a target structure, not a claim that every listed file currently exists. Keep the architecture proportionate; do not create empty folders or unnecessary abstractions without a concrete use.

**Functional scope**
- Godot project configuration, input map, main scene, and correct resource references.
- 3D player movement, camera, and interaction controls.
- One starter world and spawn point.
- Mentor NPC, dialogue, and interaction flow.
- Arabic UI shell with RTL support where needed.
- Main menu, HUD, pause/settings, lesson, and result interfaces.
- One beginner Python lesson with deterministic validation.
- Be explicit that V1's lesson validation is not a full Python interpreter.
- XP, level progression, and duplicate-reward prevention.
- Local save/resume with validation and safe handling of missing or corrupt data.
- Basic audio and usable placeholder visuals.
- Windows x86_64 export configuration, tested EXE, installer, and clean-machine validation. Android and iOS export, touch controls, and mobile device testing are explicitly V2 work.

**V1 acceptance checklist**
- [ ] Project opens in the selected Godot 4 version without critical errors.
- [ ] Main scene and all referenced resources load.
- [ ] Input actions are configured and player movement/camera work.
- [ ] NPC interaction and dialogue work; UI state does not leave controls stuck.
- [ ] Lesson opens, accepts an answer, validates it, and gives clear feedback.
- [ ] Rewards cannot be claimed repeatedly by replaying completion callbacks.
- [ ] XP handles crossing multiple level thresholds in one award.
- [ ] Save/resume survives closing and reopening the game.
- [ ] Invalid or outdated save data is handled without crashing.
- [ ] Arabic text and layout are readable.
- [ ] No critical runtime errors during a documented smoke-test session.
- [ ] Exported Windows x86_64 build installs and launches on a clean Windows machine.
- [ ] Windows installer completes install, launch, and uninstall checks.
- [ ] Build, export, and test steps are documented.

**V1 exit:** all mandatory checks pass, known limitations are documented, and a release tag such as `v1.0.0` is created.

### V2 — Mobile adaptation (Android/iOS) and Realm Expansion

**Goal:** adapt the accepted Windows V1 game to Android/iOS with touch controls and responsive layouts, then expand content after the core learning loop is reliable.

**Planned systems**
- Mobile touch joystick or equivalent movement controls and touch action buttons.
- Responsive portrait/landscape UI, safe-area handling, and touch-friendly lesson interactions.
- Android/iOS lifecycle handling, pause/resume, and save recovery.
- Android and iOS export presets, signing, packaging, and real-device validation.
- Multiple explorable regions connected through clear transitions.
- Main and side quests with explicit states and non-repeatable rewards.
- Additional reviewed lessons (initial target: at least four new lessons).
- Additional mentors, NPCs, dialogue, and activities.
- World map and checkpoints.
- Inventory/reward items only where they have a meaningful gameplay use.
- Achievements and character customization.
- Improved models, animation, effects, sound, and performance.
- Save-data migration from V1 without losing player progress.

**V2 acceptance checklist**
- [ ] Every region can be entered/exited without breaking player state.
- [ ] Quest states and reward claims persist correctly.
- [ ] Quest rewards cannot be duplicated.
- [ ] New lessons have tested instructions, validators, and feedback.
- [ ] Map, inventory, achievements, and customization persist correctly.
- [ ] V1 save migration is tested against representative save files.
- [ ] Android and iOS builds install and launch on representative real devices.
- [ ] Touch movement, jump, interaction, map, pause, and lesson workflows pass device tests.
- [ ] Responsive layouts pass portrait/landscape and safe-area checks.
- [ ] Performance, memory, thermal load, and battery usage are measured on the agreed target devices.
- [ ] No critical progression blockers remain.

**V2 exit:** acceptance checks pass and `v2.0.0` is tagged.

### V3 — Real Coding & Advanced Learning

**Goal:** move from simulated/deterministic lesson checking to secure execution of real learner code, while improving the curriculum.

**Planned systems**
- Improved code editor, syntax highlighting, output, and error presentation.
- Real Python execution through a separate isolated execution service.
- Strict limits for runtime, memory, output size, filesystem, and network access.
- Educational debugging and progressive hints.
- Structured challenges, learning paths, skill trees, and assessments.
- Additional programming languages only after the Python workflow is reliable.
- Local tracking of learning progress.

**V3 acceptance checklist**
- [ ] Learner code never runs inside the trusted game client process.
- [ ] Execution workers are isolated and disposable.
- [ ] Timeouts, memory exhaustion, and oversized output are controlled.
- [ ] Learner code cannot access host secrets or unauthorized files/network.
- [ ] Assessment results are reproducible and auditable.
- [ ] Errors and hints are understandable to beginners.
- [ ] Security review and abuse-case tests pass.

**V3 exit:** security and learning acceptance checks pass and `v3.0.0` is tagged.

### V4 — Connected World

**Goal:** add online identity and multiplayer without making the offline learning loop unnecessarily dependent on connectivity.

**Planned systems**
- Accounts and player profiles.
- Secure progression sync with explicit conflict handling.
- Group learning rooms and co-op challenges.
- Competitions and leaderboards with server-verified results.
- Friends and optional social features.
- Reporting, blocking, moderation, and age-appropriate communication defaults.
- Recovery, monitoring, and service operations.

**V4 acceptance checklist**
- [ ] Authentication and session lifecycle are secure.
- [ ] Client-side scores cannot be trusted as authoritative competition results.
- [ ] Sync conflicts are handled without silent progress loss.
- [ ] Disconnect/reconnect flows are tested.
- [ ] Reporting, blocking, and moderation workflows are operational.
- [ ] Load, privacy, and security tests pass.

**V4 exit:** operational and safety acceptance checks pass and `v4.0.0` is tagged.

### V5 — Learning Ecosystem

**Goal:** grow Code Realm into a maintainable educational ecosystem.

**Planned systems**
- AI learning assistant that explains concepts and offers hints rather than always revealing solutions.
- Contextual hints based on learner mistakes and lesson objectives.
- Practical projects and player portfolios.
- Advanced labs and learning resources.
- Completion certificates tied to transparent assessment criteria.
- Content authoring and publishing workflows.
- Teacher/mentor tools and learner progress views.
- Versioned content updates and rollback.

**V5 acceptance checklist**
- [ ] Assistant responses are grounded in the approved learning content.
- [ ] Learner data privacy and retention are documented and tested.
- [ ] Content releases are versioned and reversible.
- [ ] Certificates map to explicit, verifiable completion criteria.
- [ ] Teacher tools and permissions are tested.
- [ ] Performance, accessibility, and security reviews pass.

**V5 exit:** the ecosystem meets its documented operational and educational quality criteria.

## Cross-release systems

| System | Introduced | Long-term requirement |
|---|---|---|
| Player and world | V1 | Preserve controls while adding regions |
| Save and progression | V1 | Versioned save format and tested migrations |
| XP and levels | V1 | Consistent, non-exploitable reward rules |
| Lessons | V1 | Expandable content schema and tested validators |
| Quests and inventory | V2 | Persistent state and duplicate-reward protection |
| Code evaluation | V3 | Isolated execution service |
| Accounts and networking | V4 | Secure, optional online layer |
| AI tutor and content platform | V5 | Replaceable services and reviewed content |

## Repository and release workflow

- `main`: stable, reviewed release line.
- `develop`: optional integration branch when parallel development requires it.
- `feature/<name>`: isolated feature work.
- `fix/<name>`: focused bug fix.
- `docs/<name>`: documentation-only changes.
- Significant changes are proposed through Pull Requests; do not auto-merge.
- Do not delete existing files or Git history without review.
- Keep tests, docs, and save-data compatibility checks with the feature they support.

Use semantic versioning: major for incompatible/release milestones, minor for compatible features, patch for compatible fixes.

## Release sign-off template

- [ ] Mandatory scope completed or explicitly deferred with an owner/reason.
- [ ] Automated and manual acceptance tests passed.
- [ ] No unresolved critical defects.
- [ ] Build/export instructions updated.
- [ ] Save migration and rollback expectations tested.
- [ ] Release notes and known limitations published.
- [ ] Git tag and release artifact created.
- [ ] This roadmap's status table updated.

## Release status tracker

| Release | Status | Exit condition |
|---|---|---|
| V1 | In progress / not approved | All V1 acceptance checks pass |
| V2 | Planned | V1 approved, then all V2 checks pass |
| V3 | Planned | V2 approved, then security and learning checks pass |
| V4 | Planned | V3 approved, then online safety/operations checks pass |
| V5 | Long-term vision | V4 approved, then ecosystem checks pass |

## Decision log

| Date | Decision |
|---|---|
| 2026-12-14 | Map the existing phased roadmap to explicit V1–V5 releases and acceptance gates. |


---

## Active program update — 2026-12-19

This section records the current execution order and supersedes the older V2–V5 release mapping above wherever the sequence conflicts. The active long-range plan is [RELEASE_MAP_V1_V50.md](docs/roadmap/RELEASE_MAP_V1_V50.md). Existing V1 acceptance criteria remain applicable.

### Current verified position

- The unified Windows V1 release candidate has been built.
- The unified integration workflow completed with 137 automated Godot tests passing and the Windows build/export/install smoke checks passing. See [workflow run 50505625749](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50505625749).
- The V1 manual gameplay trial is explicitly deferred by the user. The release is **not manually accepted**, and feedback-driven gameplay fixes remain paused until observations are received.

### Current next work

The active next phase is **P1 — Shared Platform Foundation**:
- IDE framework feasibility and Godot integration proof;
- reusable workspace and project model;
- language-adapter and worker protocol contracts;
- LSP/DAP, terminal, test, and package capability interfaces;
- execution trust boundaries and future cloud/lab service contracts.

P1 preparation is tracked in [P1_FOUNDATION_PLAN.md](docs/architecture/P1_FOUNDATION_PLAN.md). Theia remains a candidate until its integration proof passes; see [IDE_ADOPTION_DECISION.md](docs/architecture/IDE_ADOPTION_DECISION.md).

No production Supabase project, Google OAuth provider, external training-platform connector, or cybersecurity lab is being created in P1. These remain later releases in the V1–V50 map.
