# Code Realm Python Workbench — implementation roadmap

## Target

Turn the current three-exercise Python Foundations Lab into a real, self-contained learning and practice environment inside Code Realm. A learner should be able to create a project, write ordinary Python, execute it, see actual output and errors, interact with a persistent session, use a terminal, install supported packages, debug, test, save, and return to the project later.

**Current state:** only the integrated lesson UI and three restricted deterministic exercise checkers exist. There is no CPython runtime, general code execution, general terminal, package manager, or debugger yet. Do not label the current Lab as a real Python IDE.

## Architecture

### 1. Game host — Godot

Godot owns the game, curriculum, local learning profile, project browser, editor/terminal presentation, and progress/reward events.

Keep the game process trusted. It must never evaluate learner source text through GDScript, an eval call, shell commands, or an in-process Python interpreter.

### 2. Python worker — separate process

Create a small versioned Windows worker/launcher, independent of the Godot process. It owns the Python runtime and project execution sessions.

Responsibilities:
- Start a Python process for a project/session and keep it alive for REPL input.
- Run a saved .py file or module and stream stdout, stderr, and exit status.
- Preserve stdin for input prompts and REPL interaction.
- Return structured diagnostics, exception locations, execution IDs, and process status.
- Restart/terminate a session cleanly; kill the complete child-process tree after timeout or user cancellation.
- Communicate with Godot through a versioned JSON message protocol over local named pipes or stdio. Do not expose a listening network port.

The worker should not receive the user's Windows credentials or unrestricted access to the home directory.

### 3. Python runtime and project environments

Use a pinned, hash-verified CPython runtime bundled with the Windows installer so the game works without requiring the learner to install Python separately.

Do not assume the minimal embeddable ZIP is a complete end-user Python installation. The official Python Windows documentation states that the embeddable distribution omits pip and is intended to be bundled as an application dependency; ordinary package management is not supported as it is for a full Python installation. Evaluate a full private CPython runtime plus a per-project virtual environment for the interactive learning environment. Pin the runtime and dependency set, include the standard library, and test upgrades before shipping.

Reference: https://docs.python.org/3/using/windows.html

Each learner project gets:
- A writable workspace directory.
- A project-local virtual environment.
- A pinned dependency/lock file.
- A project manifest with runtime version and entry point.
- Import paths that cannot escape the workspace unless a trusted library is explicitly granted.

Package installation must be an explicit user action, visible in the UI, and subject to dependency/version/hash policy. Build/install steps for native packages need separate compatibility and licence checks. Do not promise that every package on PyPI will work on every target machine.

### 4. Real editor

Provide a project explorer, file/folder creation, rename/delete, multiple tabs, save/dirty state, Python syntax highlighting, line numbers, search/replace, indentation, bracket matching, error markers, and keyboard shortcuts.

Start with the Godot CodeEdit control if it can satisfy the accessibility and editor requirements; keep editor logic separated so it can later be replaced without changing the worker protocol.

### 5. Real terminal and REPL

The terminal must display actual process output, not fabricated responses.

Provide separate modes:
- **Python Console:** persistent Python REPL with stdin/stdout/stderr and the current project environment.
- **Project Terminal:** restricted shell session rooted at the current workspace.
- **Run Output:** output for a script/test run, with an execution ID and exit code.

The shell may expose ordinary project commands and Python tooling, but it must not inherit unrestricted access to the host computer. Do not run the worker with administrator privileges. Network access is disabled by default; an explicit, reviewed package-download operation can use a narrow, controlled network path.

### 6. Debugger and quality tools

Implement in this order:
1. Syntax/import diagnostics and readable tracebacks.
2. Run current file, run project entry point, stop/restart.
3. Persistent REPL and stdin prompts.
4. Breakpoints, step over/into/out, continue, stack frames, local variables.
5. Unit test discovery and execution with per-test results.
6. Formatter, linter, type checking, and project diagnostics as optional tools.

Keep debugger control on the same local worker protocol. Test it with the same sandbox and process limits as normal execution.

## Windows isolation and resource limits

Treat learner code, imported projects, package build steps, and shell commands as untrusted.

Use a dedicated sandboxed worker identity and explicitly grant only the project workspace and required runtime files. Evaluate Windows AppContainer for file, process, credential, and network isolation. AppContainer launch requires deliberate profile and capability configuration; simply packaging the game as a desktop app does not automatically put every child process in an AppContainer.

References:
- https://learn.microsoft.com/en-us/windows/win32/secauthz/appcontainer-isolation
- https://learn.microsoft.com/en-us/windows/win32/secauthz/implementing-an-appcontainer

Use Windows Job Objects separately for process-tree control and hard limits such as memory, CPU rate/time, and termination. Job Objects are resource/process management, not a complete filesystem/network security boundary.

Reference: https://learn.microsoft.com/en-us/windows/win32/procthread/job-objects

Initial limits to implement and tune through testing (not assumed final values):
- Per-run wall-clock timeout.
- Memory cap.
- CPU/process-time cap.
- Child-process count cap.
- Workspace disk quota and maximum output size.
- No administrator token.
- No host credential inheritance or access to unrelated user files.
- Network denied by default.
- Terminate all worker descendants on timeout, close, crash, or game exit.

Security tests must cover path traversal, symlinks/reparse points, environment-variable leakage, process spawning, large outputs, runaway loops, memory exhaustion, attempts to read outside the workspace, attempts to access host credentials, and attempts to reach the network. A process that merely runs with Job Objects but has unrestricted filesystem/network access does not pass the security gate.

## Curriculum integration

Replace answer matching with real execution and test cases. Each lesson should define:
- Learning objective and prerequisite IDs.
- Arabic and English explanation.
- Starter project/files.
- Visible example and expected behavior.
- Hidden/visible tests, input/output fixtures, and scoring rules.
- Hints and common-error explanations.
- A practical mini-project and a completion rubric.

Recommended learning sequence:
1. Output, literals, variables, types, input.
2. Arithmetic, comparisons, conditions, loops.
3. Strings, lists, tuples, dictionaries, sets.
4. Functions, parameters, return values, scope.
5. Errors, exceptions, debugging, files and paths.
6. Modules, packages, virtual environments, dependency locks.
7. Classes, objects, composition, and basic design.
8. JSON, CSV, dates, regular expressions, standard library.
9. HTTP APIs, SQLite, data processing, and automation projects.
10. Testing, packaging, documentation, version control, and a capstone application.

Tie game rewards to verified test outcomes rather than checking one fixed text answer. Preserve the existing realm and profile progression; Python completions should be stored as a distinct path so they cannot corrupt realm progress.

## Milestones and acceptance gates

| Milestone | Deliverable | Acceptance gate |
|---|---|---|
| P0 — Runtime proof | Pinned CPython build and isolated worker prototype | Run a script, capture stdout/stderr, accept stdin, return exit code, restart session |
| P1 — Real execution | Script runner and persistent REPL | Variables persist in REPL; multi-file imports work; errors map to source lines |
| P2 — Workspace/editor | Explorer, tabs, save/open, syntax display | Create, edit, save, close, reopen, and run a multi-file project |
| P3 — Terminal | Restricted project shell | File navigation and Python commands run for real; current directory remains the project workspace |
| P4 — Packages | Project venv and dependency lock | Install pinned pure-Python package; import it; reproducible restore; reject invalid/unapproved install |
| P5 — Debug/test | Breakpoints, stack/locals, unit-test runner | Step controls and test results verified against known debugging fixtures |
| P6 — Security | AppContainer/restricted worker and Job Object limits | All isolation/escape/resource negative tests pass on supported Windows versions |
| P7 — Curriculum | Real-code lessons and practical projects | Every completed lesson runs real code and passes its test suite; Arabic/English paths match |
| P8 — Release | Runtime bundled in Setup and Portable | Clean Windows profile works offline for standard library; no external Python install required; upgrade/uninstall/data-retention tests pass |

## Definition of done

The Python Workbench is not complete until a learner can:
- Create a blank project and write arbitrary valid Python files.
- Run a file and see actual stdout, stderr, exit code, and tracebacks.
- Use input() and a persistent REPL.
- Create/import multiple local modules.
- Use the standard library.
- Create an isolated project environment and install supported pinned packages.
- Use a real restricted terminal.
- Debug with breakpoints and inspect variables.
- Run unit tests and see individual results.
- Save, close, reopen, and reproduce the project.
- Do all of this inside the installed game with no separate Python installation.
- Fail all host-access, network, resource-exhaustion, and process-escape tests by default.

The first release of the workbench should target Windows desktop. Mobile Python execution needs its own Android/iOS runtime, filesystem, lifecycle, and sandbox feasibility work and belongs in the mobile adaptation milestone rather than being inferred from the desktop worker.
