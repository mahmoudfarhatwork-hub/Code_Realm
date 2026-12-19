# P1 — Shared Platform Foundation Plan

- **Status:** Active preparation phase; implementation work is gated by the architecture spike.
- **Date:** 2026-12-19
- **Base revision:** `f54bac7e31de2561ebc3b5a8d50cdb2aaaf179943aafe2e5cbbba9e8e6769ab7`
- **Related:** [Platform architecture](PLATFORM_ARCHITECTURE.md), [IDE decision](IDE_ADOPTION_DECISION.md), [Python Workbench roadmap](../technical/PYTHON_WORKBENCH_ROADMAP.md), [release map](../roadmap/RELEASE_MAP_V1_V50.md).

## 1. Why P1 comes next

The V1 Windows build is available for the user's manual trial. That trial is intentionally deferred. While it is pending, work can progress on architecture and reusable platform foundations without changing gameplay or guessing at user-reported defects.

P1 must prevent each language, learning path, and future lab from creating a separate editor, terminal, project model, or security boundary.

## 2. P1 objective

Create one shared technical foundation that can later host:
- real programming-language adapters;
- one editor/workspace experience;
- language servers and debug adapters;
- project-scoped terminal and test interfaces;
- a replaceable local/cloud execution backend;
- future account, content, challenge, external-connector, and lab services.

P1 defines and proves interfaces. P2/V3 builds the first complete real Python workflow. P3/V4 adds additional languages with their actual compilers or runtimes.

## 3. Scope

### Included in P1

1. **IDE feasibility:** test Theia inside the Godot Windows application; compare a supervised companion window and Monaco fallback.
2. **Workspace contract:** project identity, workspace root, file operations, language/runtime profile, manifests, dependency metadata, and persistence expectations.
3. **Language adapter contract:** how the IDE discovers a language, requests diagnostics, runs/builds/tests, and reports structured output.
4. **Worker protocol:** versioned request/response/event model between the trusted UI and a separate worker supervisor.
5. **Tooling interfaces:** LSP for editor intelligence, DAP for debugger integration, and explicit terminal/test/package capabilities.
6. **Security model:** untrusted learner-code boundary, workspace-only file access, process/resource limits, network policy, cleanup, and audit events.
7. **Platform API contracts:** conceptual boundaries for identity, profile, progress, content, projects, challenges, lab sessions, and external connectors.
8. **Verification harness:** tests for bridge startup/shutdown, malformed requests, workspace path restrictions, adapter discovery, and worker lifecycle.

### Explicitly not included in P1

- No changes to player movement, scenes, characters, quests, art, or existing V1 gameplay.
- No production Python interpreter integration; that belongs to P2/V3.
- No claim that other languages are operational.
- No live Supabase project, Google OAuth credentials, accounts, or cloud schema.
- No external TryHackMe, Hack The Box, or CyberTalents content copying or account linking.
- No working CTF catalogue or security lab deployment.
- No multiplayer, public chat, payments, or public profiles.
- No broad dependency install or unreviewed extension marketplace.

## 4. Work breakdown

### P1.0 — Repository and contract inventory
- Confirm the unified root Godot project and current test baseline.
- Inventory existing local save/progression APIs and Python lesson interface.
- Record existing data models and identify migration-sensitive fields.
- Keep the current V1 code untouched unless a separate, independently verified blocker is found.

**Exit:** a short inventory and list of interfaces to preserve.

### P1.1 — IDE integration proof
- Create a disposable spike branch or separate prototype folder.
- Package a minimal Theia browser application.
- Test the supported WebView2/Godot host route.
- Measure companion-window fallback and Monaco alternative only as necessary.
- Record exact versions, licenses, startup time, memory, package size, offline behavior, and known gaps.

**Exit:** an accepted GO / CONDITIONAL GO / NO-GO decision using the checklist in `IDE_ADOPTION_DECISION.md`.

### P1.2 — Workspace and project model
Define a versioned workspace manifest with:
- project ID and schema version;
- project name and supported language ID;
- runtime/toolchain profile ID;
- workspace-relative file list;
- entry point and build/test configuration;
- dependency manifest/lockfile references;
- content/lesson association where applicable.

All file operations must resolve under the workspace root. No arbitrary host paths are permitted by default.

**Exit:** create/open/rename/save/close/reopen contract tests pass against a temporary workspace.

### P1.3 — Language adapter interface
Define the adapter capabilities and their required/optional support:
- discover and validate runtime;
- provide language configuration and language-server settings;
- run or build a project;
- execute tests;
- format/lint where available;
- attach a debugger where supported;
- manage dependencies through a controlled package workflow;
- report stdout, stderr, exit status, diagnostics, and structured failures.

The adapter declares actual runtime/compiler identity and version. A lesson validator or code highlighter is not a language runtime.

**Exit:** at least one fake/mock adapter passes the protocol conformance suite without being presented as a real language implementation.

### P1.4 — Worker protocol and supervisor design
Use a versioned local IPC contract (named pipes or supervised stdio for the Windows desktop implementation). Do not expose an unauthenticated listening network service.

Required message classes:
- start/stop session;
- open/save/list workspace file;
- run/build/test request;
- stdin input;
- stdout/stderr/diagnostic event;
- cancel/timeout/exit event;
- health/version/capability handshake.

Every request has an ID, protocol version, project/session scope, bounded payload size, and explicit timeout.

**Exit:** protocol schema validation and worker lifecycle tests pass using a harmless test process.

### P1.5 — Security and resource policy
- Keep Godot and the IDE backend trusted and separate from learner processes.
- Start with no network access for learner code.
- Restrict filesystem access to an assigned project workspace and required runtime files.
- Apply OS-enforced restrictions and resource limits to every worker process tree.
- Treat package installation/build steps and imported native components as untrusted.
- Keep credentials, service keys, and unrelated projects outside worker access.
- Ensure cancellation, crash recovery, and teardown remove child processes and temporary state.

**Exit:** threat model and negative tests are agreed before P2 begins.

### P1.6 — Platform contracts
Define API shapes and ownership for identity, profile, progress, content, projects, portfolio, challenges, lab sessions, and external integrations. This is contract design only; implementation occurs at its roadmap stage.

**Exit:** each contract specifies owner, authorization, versioning, idempotency, retention, errors, and migration approach.

### P1.7 — P1 verification and handoff
- Run protocol and workspace test suites.
- Run Godot import/start smoke tests to catch accidental integration regressions.
- Verify no learner code is executed by CI or the trusted client.
- Review dependency licenses and version pins.
- Produce a P1 acceptance report and implementation ADRs.

**Exit:** P1 is approved for the Python worker implementation in P2/V3.

## 5. P1 acceptance criteria

- [ ] The chosen IDE host route has passed its proof or a documented fallback is accepted.
- [ ] A single workspace/project contract supports multiple language IDs.
- [ ] The language adapter contract separates editor intelligence from actual execution.
- [ ] The worker protocol is versioned and rejects malformed or oversized messages.
- [ ] The worker lifecycle is fully supervised and cleanly terminates descendants.
- [ ] File access is workspace-scoped.
- [ ] Terminal, debugger, tests, and package management are capability interfaces rather than language-specific game code.
- [ ] Identity/cloud/lab integration boundaries are documented without introducing production credentials or services.
- [ ] Threat-model review and negative tests are complete.
- [ ] Existing V1 automated checks remain green after any code-level P1 change.
- [ ] A human review confirms the P1 contracts are clear enough to implement Python once and reuse for other languages.

## 6. Branch and review policy

- Keep architecture preparation on `architecture/p1-platform-foundation`.
- Keep the V1 Windows gameplay feedback queue paused until the user reports test observations.
- Use separate feature branches for the actual IDE spike and later worker implementation.
- Open a pull request for review; do not merge automatically.
- If the spike needs Godot project files, put those changes in a separate, testable prototype or branch rather than mixing them into the documentation PR.

## 7. First implementation tasks after this plan

1. Build the Theia/Godot host proof.
2. Decide GO / CONDITIONAL GO / NO-GO.
3. Freeze workspace and language-adapter contracts.
4. Implement a minimal protocol mock and lifecycle tests.
5. Begin the real Python worker only after the shared interfaces pass review.
