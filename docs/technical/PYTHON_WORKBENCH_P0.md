# Python Workbench — P0 implementation snapshot

**Snapshot date:** 2026-12-21  
**Work branch:** `feat/python-workbench-p0`  
**Starting revision:** `2ddb3731c2ec0ef77a89bb965c2146ec9c26fc84b1d944d1cf1e01ca15d4daec`

## What this increment adds

### Development CPython worker prototype

`python_workbench/worker.py` implements a versioned newline-delimited JSON protocol over standard input/output:

- `handshake`: reports the actual CPython implementation and runtime version.
- `run_project`: creates a temporary multi-file workspace, starts a real CPython child process, passes standard input, and returns stdout, stderr, exit code, timeout/output-limit status, and duration.
- `shutdown`: ends the protocol loop.

The prototype enforces request, file-count, file-size, total-project-size, stdin, execution-time, and output-size limits. It rejects absolute paths, traversal segments, Windows drive paths, and non-Python entry points. The child process receives a reduced environment rather than inheriting the complete parent environment.

**Critical security boundary:** this is a development/CI proof, not a sandbox. Learner code can still access resources available to the account running the worker. Execution is disabled unless `CODE_REALM_ENABLE_UNSANDBOXED_DEV_RUNNER=1` is explicitly set. Do not connect it to the game UI, distribute it, or run untrusted projects with it. Timeouts and output limits are reliability controls, not a filesystem/network security boundary.

### Bilingual course content

`data/curriculum/python_fundamentals.json` provides 12 ordered Arabic/English lessons covering output, variables and types, input and conversion, arithmetic, comparisons and logic, conditionals, `for`, `while`, strings, lists, dictionaries, and functions. Each lesson includes concepts, a worked example, starter code, a reference solution, bilingual instructions and hints, executable stdin/stdout fixtures, and a bilingual quiz.

All lesson reference solutions are executed with actual CPython against every fixture. The suite validates **28 fixtures** across all 12 lessons. This course remains separate curriculum data: it is not yet wired into the Godot Python Lab or saved in-game as course progress.

`python_workbench/curriculum.py` validates the bilingual schema, ordered lesson IDs, concepts, exercise fixtures/solutions, and quiz answer ranges.

## Local verification

- Worker tests: 10 passed.
- Curriculum tests: 6 passed.
- Total: **16 passed, 0 failed** on local CPython 3.13.5.
- All **28 exercise fixtures** matched their expected stdout in real CPython runs.
- Includes execution, stdin, multi-file imports, syntax failures, timeouts, output bounds, disabled-by-default behavior, traversal rejection, protocol validation, and course schema regression tests.
- Pinned CPython 3.14.11 CI passed on both Linux and Windows after fixing Windows CRLF normalization.
- Push validation: https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50793083434
- Pull-request validation: https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50793093085

## Not included yet

- CPython is not bundled in the Windows Setup or portable build.
- No game UI integration or production arbitrary-code execution.
- No persistent REPL, shell, package manager, debugger, test explorer, or virtual-environment manager.
- No Windows AppContainer launch or verified workspace ACL boundary.
- No Windows Job Object process-tree, CPU, memory, and process-count limits.

## Required next gates

1. Implement and test a Windows AppContainer worker with a workspace-only filesystem grant and no network capabilities.
2. Assign the worker and descendants to a Windows Job Object with tested process-tree termination and hard CPU, memory, process-count, and time limits.
3. Add negative tests for outside-workspace reads, symlink/reparse-point traversal, credential/environment leakage, network access, child-process escape, runaway loops, memory pressure, and oversized output.
4. Only after those gates pass, integrate the worker protocol with Godot and enable it through the production sandboxed entry point.
5. Bundle a hash-verified CPython runtime in the Windows package and validate clean-machine/offline startup. The official embeddable ZIP is not a complete end-user Python installation with pip; package management needs a deliberately provisioned project environment.
6. Replace the three deterministic starter checkers with real execution tests linked to this course and verify completion rewards against all required fixtures.

## References

- CPython 3.14.11: https://www.python.org/downloads/release/python-31411/
- Python on Windows: https://docs.python.org/3.14/using/windows.html
- AppContainer isolation: https://learn.microsoft.com/en-us/windows/win32/secauthz/appcontainer-isolation
- Windows Job Objects: https://learn.microsoft.com/en-us/windows/win32/procthread/job-objects
