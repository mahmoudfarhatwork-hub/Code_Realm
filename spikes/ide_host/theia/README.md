# Code Realm — Minimal Theia Browser IDE Spike

**Status:** dependency manifest prepared; not installed, built, or integrated yet.

## Purpose

This is the smallest intended Theia browser application baseline for the second stage of the IDE proof. It is separate from the production Godot game. The first stage remains the WRY WebView host smoke test in the parent spike folder.

The app includes the core editor, Monaco, file explorer/workspace, preferences, markers, output, and workspace search. It deliberately does not include:

- Theia terminal or task runner;
- Theia debugger;
- VS Code extension host or Open VSX marketplace;
- Theia AI providers or telemetry packages.

Those features must not be exposed until Code Realm has reviewed extension provenance and routed all shell, execution, debugging, and package operations through its own restricted worker interfaces.

## Version and host requirements

- Theia packages and CLI: **1.78.0** (all direct Theia dependencies pinned to this exact version).
- Node.js: **24 or newer**, matching Theia 1.78.0's declared engine requirement.
- Theia target: browser frontend with a local Node.js backend.
- Host: Godot WRY v1.0.2, only after Stage A of the parent spike passes on Windows.

## Development-only commands

After resolving and committing a reviewed `package-lock.json`:

```powershell
npm ci
npm run build:production
npm run start -- --hostname 127.0.0.1 --port 3000
```

The Theia CLI exposes the backend `--hostname` and `--port` options. The process supervisor must always pass `127.0.0.1` and a selected local port; do not bind to `0.0.0.0`, a LAN address, or a public interface.

The commands above are not an end-user launch script. A future packaged Code Realm supervisor will start the bundled Node runtime and Theia backend, authenticate the local session, verify the listening endpoint, and terminate the process tree.

## Build gates before adoption

1. Generate and review the npm lockfile on Node 24.
2. Run a clean `npm ci` and production build.
3. Check package licenses and transitive dependencies.
4. Verify the backend binds only to loopback.
5. Verify workspace persistence through a multi-file fixture.
6. Confirm no terminal, task, debugger, extension marketplace, or code execution feature is enabled.
7. Load the browser frontend inside the successful WRY Stage A host.
8. Measure startup, RAM, CPU, output size, and clean-install behavior.

## Current limitations

- No lockfile has been generated yet.
- The application has not been installed or built.
- No language server is connected.
- No runtime/compiler, terminal, debugger, package manager, or learner-code execution is provided.
- No Supabase, Google sign-in, accounts, or cyber labs are connected.
- This is a dependency manifest and test target, not a completed IDE.
