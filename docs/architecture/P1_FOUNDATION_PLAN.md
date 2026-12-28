# P1 — Shared Platform Foundation Plan

- **Status:** Active preparation phase; implementation is gated by the architecture and host spike.
- **Date:** 2026-12-19
- **Base revision:** `f54bac7e31de2561ebc3b5a8d50cdb2aaaf179943aafe2e5cbbba9e8e6769ab7`
- **Related:** [Platform architecture](PLATFORM_ARCHITECTURE.md), [IDE adoption decision](IDE_ADOPTION_DECISION.md), [IDE host spike report](IDE_HOST_SPIKE_REPORT.md), [contract definitions](contracts/README.md), [Python Workbench roadmap](../technical/PYTHON_WORKBENCH_ROADMAP.md), [release map](../roadmap/RELEASE_MAP_V1_V50.md).

## 1. Why P1 comes next

The V1 Windows build is available for the user's manual trial. That trial is intentionally deferred. While it is pending, work can progress on architecture and reusable platform foundations without changing gameplay or guessing at user-reported defects.

P1 must prevent each language, learning path, and future lab from creating a separate editor, terminal, project model, or security boundary.

## 2. P1 objective

Create one shared technical foundation that can later host:
- one editor/workspace experience;
- real language adapters and toolchains;
- language servers and debug adapters;
- project-scoped terminal, test, and package interfaces;
- a replaceable local/cloud execution backend;
- future account, content, challenge, external-connector, and lab services.

P1 defines the contracts and proves the host integration. V3 builds the first complete real Python workflow; V4 adds additional languages with their actual compilers or runtimes.

## 3. Scope

### Included in P1

1. IDE framework and Godot host feasibility: custom Theia browser app + Godot WRY on Windows, with Theia Electron and Monaco alternatives.
2. Versioned workspace/project manifest and safe relative-path rules.
3. Language-adapter descriptor and capability contract.
4. Worker request/event envelope and local IPC protocol.
5. LSP/DAP, terminal, test, and package capability interfaces.
6. Worker supervision, workspace-only file policy, process/resource controls, network policy, cleanup, and audit events.
7. Conceptual platform API contracts for identity, profile, progress, content, projects, challenges, lab sessions, and external connectors.
8. Verification harness for schema validity, workspace path traversal rejection, malformed worker messages, adapter discovery, and worker lifecycle.

### Explicitly not included in P1

- No changes to player movement, scenes, characters, quests, art, or current V1 gameplay.
- No production Python interpreter integration; that belongs to V3.
- No claim that any additional language is operational.
- No live Supabase project, Google OAuth credentials, user accounts, or production cloud schema.
- No external TryHackMe, Hack The Box, or CyberTalents content copying or account linking.
- No active CTF catalogue or deployed cybersecurity labs.
- No multiplayer, public chat, payments, or public profiles.
- No unrestricted shell, real learner-code execution, or broad unreviewed extension marketplace.

## 4. Work breakdown

### P1.0 — Repository and contract inventory
- Confirm the unified root Godot project and current automated-test baseline.
- Inventory existing local save/progression APIs and Python lesson interface.
- Record migration-sensitive data and interfaces that must remain compatible.
- Keep V1 gameplay code untouched unless a separate independently verified blocker is found.

**Exit:** inventory and interface-preservation checklist.

### P1.1 — IDE host feasibility

**P1.1A — WRY host proof:** use the isolated scaffold in `spikes/ide_host/`. The PowerShell launcher creates a temporary Godot 4.8 project outside the repository, downloads Godot WRY v1.0.2, verifies its pinned SHA-256, and opens a local static page. Test the native overlay, JS/GDScript round-trip, focus, keyboard, mouse, clipboard, resize, and close behavior. This stage does not run learner code and does not modify the production game.

**P1.1B — Theia frontend proof:** a minimal Theia v1.78.0 browser dependency manifest is prepared under `spikes/ide_host/theia/`; it pins all direct Theia packages and CLI, requires Node 24+, and excludes terminal, task, debugger, VS Code extension host, and VSX registry packages. Do not install/build it until P1.1A passes. Then generate and commit a reviewed lockfile, build the browser app, load it through WRY, and test workspace save/reopen, LSP diagnostics, local backend authentication, loopback-only binding, and child-process cleanup.

For both stages, record exact versions, licenses, startup time, resource use, package size, offline behavior, and manual Windows observations.

**Exit:** Stage A manual Windows checks pass, then Stage B passes its integration/security checklist; GO / CONDITIONAL GO / NO-GO is recorded in [IDE adoption decision](IDE_ADOPTION_DECISION.md).

### P1.2 — Workspace/project model
Define a versioned workspace manifest with:
- project ID and schema version;
- project name and supported language ID;
- runtime/toolchain profile ID;
- workspace-relative file list;
- entry point and build/test profile references;
- dependency manifest and lockfile references;
- curriculum/lesson association where applicable.

All file operations must resolve under the workspace root. No absolute host paths, parent traversal, alternate data streams, or symlink escapes are allowed by default.

**Exit:** create/open/rename/save/close/reopen contract tests pass against a temporary workspace.

### P1.3 — Language adapter interface
Define the adapter's required and optional capabilities:
- identify and validate a real runtime/compiler;
- provide language configuration and language-server settings;
- run or build projects;
- execute tests;
- format/lint where available;
- attach a debugger where supported;
- manage dependencies through a controlled package workflow;
- report stdout, stderr, exit status, diagnostics, and structured errors.

Every adapter declares the actual compiler/runtime identity and version. A lesson validator or code highlighter is not a language runtime.

**Exit:** mock adapter passes protocol conformance but is explicitly labelled mock and cannot be reported as a supported language.

### P1.4 — Worker protocol and supervisor
Use a versioned local IPC contract (named pipes or supervised stdio for the Windows desktop implementation). Do not expose an unauthenticated listening TCP service.

Message families:
- session start/stop;
- workspace list/read/write;
- run/build/test request;
- stdin and cancellation;
- stdout/stderr/diagnostic/progress/exit event;
- worker health and capability handshake.

Each message has a protocol version, unique ID, bounded payload, project/session scope, and explicit timeout.

**Exit:** schema validation, malformed-message rejection, and worker-lifecycle tests pass with a harmless fixture process.

### P1.5 — Security/resource policy
- Keep Godot and the IDE backend separate from learner processes.
- Default learner network access to denied.
- Restrict filesystem access to a dedicated project workspace and required runtime files.
- Apply OS-enforced identity restrictions and process/resource limits to the whole worker tree.
- Treat package installation, build steps, native extensions, and shell commands as untrusted.
- Keep credentials and unrelated projects outside worker access.
- Ensure cancellation, crash recovery, and teardown remove child processes and temporary state.

**Exit:** threat model and negative tests are approved before V3 implementation begins.

### P1.6 — Platform contracts
Define API ownership and data boundaries for identity, profile, progress, content, projects, portfolio, challenges, lab sessions, and external integrations. This is contract design only; live services are added at their roadmap stage.

**Exit:** each contract defines owner, authorization, versioning, idempotency, privacy/retention, errors, and migration behavior.

### P1.7 — Verification and handoff
- Run contract/schema tests.
- Run Godot import/start smoke tests to detect accidental project regressions.
- Confirm no learner code is executed by CI or the trusted client.
- Review dependency licenses and pinned versions.
- Produce P1 acceptance report and implementation ADRs.

**Exit:** P1 approved for V3 Python Workbench implementation.

## 5. P1 acceptance criteria

- [ ] IDE/host route has passed its proof or a documented fallback is accepted.
- [ ] One workspace contract supports multiple language IDs.
- [ ] Language adapter contract separates editor intelligence from actual execution.
- [ ] Worker protocol is versioned and rejects malformed/oversized messages.
- [ ] Worker lifecycle is supervised and terminates descendants.
- [ ] File access is workspace-scoped and traversal-safe.
- [ ] Terminal, debugger, tests, and package management are capability interfaces rather than privileged game-client code.
- [ ] Account/cloud/lab integration boundaries are documented without production credentials or services.
- [ ] Threat model and negative tests are complete.
- [ ] Existing V1 automated checks remain green after any code-level P1 change.
- [ ] Human review confirms the contracts can implement Python once and reuse the foundation for other languages.

## 6. Branch and review policy

- Architecture and contract changes stay on `architecture/p1-platform-foundation`.
- The V1 manual trial remains pending; gameplay feedback fixes stay paused until observations are provided.
- Keep the IDE host spike disposable and separate from production game scenes.
- Significant implementation work gets focused PRs; do not auto-merge.
- Do not replace or delete existing files or Git history without review.

## 7. First implementation tasks after contract review

1. Build the minimal Theia browser app and Godot WRY host proof.
2. Decide GO / CONDITIONAL GO / NO-GO based on tests, not preference.
3. Freeze workspace and language-adapter contracts.
4. Implement protocol validation and worker lifecycle tests.
5. Begin the real Python worker only after the shared interfaces pass review.
