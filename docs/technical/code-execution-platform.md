# Code Execution Platform — trust boundary and desktop worker

## Current status

The game currently has no general-purpose code execution service. Its three Python foundation exercises use a restricted deterministic checker. This document defines the future boundary for real learner code; the detailed implementation and acceptance sequence are in PYTHON_WORKBENCH_ROADMAP.md.

## Non-negotiable boundary

Never execute learner code inside the Godot game process, the trusted build pipeline, a CI runner containing secrets, or a shared environment containing another learner's data.

For the first real workbench release, use a separate local Windows worker process. A future hosted/cloud execution service may reuse the same versioned worker protocol, but it is a separate service with its own authentication, quotas, queue, tenant isolation, and security review.

## Desktop worker components

1. **Godot host:** editor, project explorer, curriculum, run controls, result presentation, and progress events.
2. **Local worker supervisor:** starts, authenticates, monitors, restarts, and terminates worker processes.
3. **Python runtime:** pinned CPython build plus one virtual environment per learner project.
4. **Workspace manager:** assigns a dedicated project directory and validates every path operation.
5. **Execution session:** handles REPL state, script execution, stdin/stdout/stderr, exit codes, and cancellation.
6. **Debugger/test adapters:** connect debugging and test protocols over local IPC.
7. **Package manager adapter:** installs explicitly approved/pinned packages into the active project environment.
8. **Cleanup and audit:** deletes temporary data and retains only justified local session metadata.

Use local named pipes or stdio for Godot-to-worker communication. Do not expose a listening TCP port.

## Windows isolation

Treat learner code, project files, native wheels, package build steps, and shell commands as untrusted.

Evaluate AppContainer or an equivalent Windows-enforced restricted execution identity. Explicitly grant only the project workspace and required runtime files. Disable network access by default and do not pass the host user's credentials or unrestricted home-directory access to the worker.

Use Job Objects separately to manage the worker process tree and enforce resource limits such as memory, CPU rate/time, and termination. Job Objects are not a substitute for filesystem/network isolation.

References:
- https://learn.microsoft.com/en-us/windows/win32/secauthz/appcontainer-isolation
- https://learn.microsoft.com/en-us/windows/win32/secauthz/implementing-an-appcontainer
- https://learn.microsoft.com/en-us/windows/win32/procthread/job-objects

## Hosted execution — later option

If the product later supports cloud execution, add:
- authenticated submission gateway and account-level quotas;
- a job queue with bounded concurrency and backpressure;
- isolated ephemeral workers by runtime/version;
- per-job workspace, resource limits, network policy, and cleanup;
- structured result normalization and privacy-aware retention;
- security review and abuse/cost controls.

Do not add a cloud service just to implement the first offline Windows workbench. Keep the local worker protocol versioned so the client can later support a remote backend without mixing it into the trusted Godot process.
