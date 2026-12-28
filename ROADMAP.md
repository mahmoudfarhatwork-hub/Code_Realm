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
**Outputs:** one starter hub, a first mentor quest, player movement, interaction, a constrained lesson-practice interface, persisted lesson/progression results, save/resume, and automated smoke tests. A general-purpose code editor and portfolio artifact are later product capabilities, not completed V1 scope.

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

The repository contains one unified Godot 4.8 Windows-first V1 project. The merged V1 baseline includes a playable shared hub, third-person player/camera, ten realm and mentor definitions, portals, LimboAI enemy/NPC behavior, bilingual UI, local progression, one Logic Beacon starter quest, pause/settings, and a three-exercise restricted-checker Python Foundations Lab.

PR #12 was merged on 2026-12-23. The current `main` baseline is `9e7cb538b4db4d24ad7609cf120096e56dda889fadc3a3529228f9aa88c11160`. The latest end-to-end evidence is on Draft PR #14 commit `cf3d1dfa47a0aa5b03ae279c27f867e76925a735847f0b833225b81d1f60191d`: [Unified Repository Integration run 51779868772](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/51779868772). It passed 567 Godot checks, imported all 92 existing GLB files inside the actual game project (2,215 MeshInstance3D nodes, 2,215 surfaces, zero failures), and passed Linux validation plus Windows EXE/Setup/install/launch/uninstall acceptance.

PR #14 remains Draft and is not merged. PR #13 remains Draft and contains a standalone CPython worker proof and expanded curriculum; it is not integrated into the Godot game and is not a hardened, user-facing sandbox. PR #11 also remains Draft. The project is still a Windows release candidate, not an approved commercial release. Physical-device manual acceptance, visual/accessibility/performance review, commercial asset-license sign-off, final PR review, and release sign-off remain open.

The current Python lesson validator in `main` remains restricted and deterministic. It does not execute arbitrary learner Python. No production backend, multiplayer service, or online account system is represented as complete.


---

# Release map: V1–V5

The phases above describe the product's delivery sequence. This section maps them to named product releases. The mapping is intentionally conservative: later capabilities are not pulled into V1 just because they appear in the long-term vision.

| Release | Name | Main outcome | Planned status |
|---|---|---|---|
| V1 | Windows Desktop Foundation / Vertical Slice | One complete playable learning loop on Windows PC | Windows release candidate; manual acceptance pending |
| V2 | Mobile Adaptation + Realm Expansion | Android/iOS support, touch UI, then broader regions and lessons | Planned |
| V3 | Real Coding & Advanced Learning | Secure real code evaluation and deeper learning paths | Planned |
| V4 | Connected World | Accounts, social features, and multiplayer | Planned |
| V5 | Learning Ecosystem | AI learning assistant, creator tools, and content platform | Long-term vision |

## Release gates

A release is not complete because its files exist or its code has been written. It is complete only after its acceptance checks pass, its documentation is updated, and a tagged release is prepared.

### V1 — Foundation / Vertical Slice

**Goal:** deliver a small, stable Godot game that proves the core learning loop: start game → enter the first world → move → interact with a mentor → open a lesson → submit an answer → receive feedback/reward → save and resume.

**Current repository structure (key entry points, not an exhaustive file listing):**

```text
Code_Realm/
├── project.godot
├── scenes/main.tscn
├── scripts/
│   ├── main_game.gd
│   ├── game_ui.gd
│   ├── player_controller.gd
│   ├── enemy_ai.gd
│   ├── npc_navigation.gd
│   └── python_lab.gd
├── systems/
│   ├── progress_store.gd
│   ├── game_catalog.gd
│   ├── lesson_engine.gd
│   ├── limbo_ai_factory.gd
│   └── ai_tasks/
├── assets/models/
│   ├── player/
│   ├── mentors/
│   ├── npcs/
│   ├── worlds/
│   └── enemies/
├── addons/limboai/
├── localization/
├── data/lessons/
├── tests/
├── GAME_DELIVERY/
└── docs/
```

The repository contains one Godot project at the root. `GAME_DELIVERY/` contains source packages, delivery documentation, verification tools, and the Windows release pipeline; it is not another Godot project.

**Functional scope**
- Godot project configuration, input map, main scene, and correct resource references.
- 3D player movement, camera, and interaction controls.
- One shared playable hub and ten realm/mentor definitions with portals. The ten definitions are not ten independently authored playable regions.
- Mentor NPC, dialogue, and interaction flow.
- Arabic UI shell with RTL support where needed.
- Main menu, HUD, pause/settings, lesson, and result interfaces.
- Three sequenced bilingual Python foundation lessons with deterministic validation.
- Be explicit that V1's lesson validation is not a full Python interpreter.
- A persisted Logic Beacon starter quest, mentor dialogue, and HUD quest state.
- XP, level progression, a one-time quest badge/reward, and duplicate-reward prevention.
- Local save/resume with validation and safe handling of missing or corrupt data.
- Basic audio and usable placeholder visuals.
- Windows x86_64 export configuration, tested EXE, installer, and clean-machine validation. Android and iOS export, touch controls, and mobile device testing are explicitly V2 work.

**V1 acceptance checklist and evidence**

The automated items below were exercised by the successful baseline run on 2026-12-19 (commit `3d84a49ba2fd46223cb4000900cf31c3c7cee86a0a5fbfec2152be16406838a9`). They must be rerun on the latest PR head before final approval.

- [x] Project opens in Godot 4.8 stable with a successful headless import/parser pass.
- [x] Root main scene, gameplay scene, LimboAI extension, and required runtime resources initialise in CI.
- [x] The hub runtime loads the ten realm/mentor definitions and creates ten portals.
- [x] Mentor dialogue, lesson flow, HUD, pause/settings routing, and progression are covered by Godot tests.
- [x] Three bilingual Python foundation lessons use deterministic validation, with explicit disclosure that this is not a full Python interpreter.
- [x] XP handles crossing multiple level thresholds in one award.
- [x] Completed worlds, quest rewards, and Python lesson rewards are protected against duplicate claims.
- [x] Save validation, corrupt-primary recovery, backup preservation, and version 1/2 to version 3 migration are covered by automated tests.
- [x] Windows x86_64 EXE export and headless startup passed.
- [x] Windows NSIS installer build, silent install, installed launch, and uninstall passed in GitHub Actions.
- [ ] Latest PR #12 additions (English quest-state UI, pause/settings language rebuild, forced save-write rollback, and test-summary regression) must pass a fresh CI run.
- [ ] Player movement, camera feel, and interaction controls have a complete visual/manual Windows playthrough.
- [ ] Arabic text shaping/RTL readability and overall UI accessibility pass a visual review.
- [ ] Clean-machine Windows install and save/reload acceptance pass on physical hardware.
- [ ] Minimum supported hardware performance and asset redistribution rights are reviewed.

**V1 exit:** automated checks pass on the final candidate, all required manual Windows acceptance items pass, known limitations are documented, and a release tag such as `v1.0.0` is prepared.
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
- `development/full-game`: integration branch used for the unified game while the final release line is reviewed.
- `feature/<name>` or `v1/<name>`: isolated feature work.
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
| V1 | Windows release candidate / not approved | Current-head CI, manual Windows acceptance, and release sign-off pass |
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
