# IDE Adoption Decision — Theia Candidate

- **Status:** Theia is a candidate for a proof of concept, not yet an adopted dependency.
- **Date:** 2026-12-19
- **Decision gate:** P1 IDE integration spike.

## 1. Decision to make

Code Realm needs a full development environment inside the product experience: editor, project explorer, terminals, diagnostics, language tools, debugging, tests, and package workflows. Building all of that from zero would duplicate a mature ecosystem. Embedding the complete Microsoft Visual Studio desktop application is not a practical in-process integration strategy for a Godot game.

The preferred direction is to reuse an extensible IDE framework and integrate it with Godot through a narrow, versioned bridge.

## 2. Candidates

| Candidate | Strengths | Limitations | Current position |
|---|---|---|---|
| Eclipse Theia Platform | Customizable full IDE framework; modular extensions; browser and Electron deployments; existing editor, project, terminal, and extension ecosystem; language support through LSP/DAP. | It is a separate web/Node application architecture; embedding its browser front end inside Godot needs a technical proof; VS Code extension compatibility is not 100%; runtimes and compilers are still separate. | **First candidate to test.** |
| Monaco Editor | Mature code editor component; can be hosted in a web view; good fit for a custom Code Realm surface. | It is an editor, not a complete IDE; Code Realm would still need to create file explorer, terminal UX, workspace, extension model, debugger integration, and other product systems. | Fallback if Theia integration fails or is too heavy. |
| Full Visual Studio / VS Code application | Mature standalone developer tools and language ecosystems. | Full desktop applications are not designed to be embedded as a child control inside Godot; external window/context switching weakens the game experience; redistribution and marketplace terms require separate review. | Do not attempt to embed the full application. |

## 3. Why Theia is the leading candidate

The official Theia documentation describes a modular platform for building custom IDEs. It can run as a browser application or desktop application, and supports Theia extensions plus compatible VS Code extensions through its extension mechanism. It reuses editor technologies such as Monaco but is not a fork of VS Code.

Theia has a frontend and backend architecture. The frontend is browser-based; the backend runs on Node.js. They communicate through JSON-RPC over WebSockets or HTTP. This makes a local, packaged IDE feasible in principle, but it does **not** prove that its frontend can be embedded as a native Godot panel without a bridge/plugin.

Important limitations:
- Some VS Code extensions or APIs may not work in Theia.
- The default VS Code extension source is Open VSX; availability and compatibility must be checked per extension.
- Theia does not bundle Python, Java, C/C++, .NET, Node.js, PHP, Go, Rust, or other language runtimes automatically.
- Theia does not automatically provide the execution sandbox required by Code Realm.
- The project license and all bundled extension/toolchain licenses must be reviewed for the planned redistribution and packaging model.

## 4. Proposed product arrangement

Preferred target, subject to the spike:

1. Godot remains the host for the game, lesson flow, player progression, and world UI.
2. Theia provides the IDE surface and editor/workspace features.
3. A local bridge connects game actions to IDE actions using a versioned, authenticated interface.
4. A worker supervisor separately launches real compilers/interpreters and controls untrusted code.
5. Language servers and debug adapters provide language-specific editor intelligence and debugging where supported.
6. The IDE does not receive server secrets or direct access to unrestricted host paths.

Possible hosting options to evaluate:

- **A. Embedded web view:** package a Theia browser frontend and host it in an approved WebView2 integration within the Godot window. The local backend must bind only to loopback, use a per-launch unguessable session token, validate origin and requests, and shut down with the game.
- **B. Companion window:** package a branded Theia desktop/browser window launched and supervised by the game. Use this only if the embedded view is not sufficiently stable or supportable.
- **C. Custom Monaco surface:** if Theia is too heavy or cannot be reliably hosted, use Monaco for the editor view and compose only the missing IDE functions needed by Code Realm. Reuse LSP/DAP and actual runtime tools rather than building language intelligence from scratch.

The spike must compare user experience, reliability, security, RAM/CPU, startup time, offline operation, installer size, licensing, and maintenance burden.

## 5. P1 proof-of-concept plan

Build a disposable prototype outside the production game branch. It should:
- start the Godot shell and the candidate IDE together;
- show the IDE in the same application window if option A is being tested;
- open, edit, save, close, and reopen a small multi-file workspace;
- display Python syntax and diagnostics using a language server;
- launch a harmless test program only through a separate worker proof, never inside Godot;
- demonstrate a restricted project-scoped terminal, not an unrestricted host shell;
- send a lesson/run request from Godot to the IDE and return a structured result;
- cleanly stop the IDE backend and child processes when the game exits;
- work from a packaged/offline installation after all required components are bundled;
- record memory, CPU, startup time, and package size on a representative Windows device;
- validate Arabic UI layout while keeping code, paths, and terminal output correctly left-to-right.

Do not introduce production Supabase credentials, real learner accounts, or cyber labs into this prototype.

## 6. Acceptance gates

Theia is adopted only if all mandatory checks pass:

- [ ] A stable integration path exists with no external browser requirement.
- [ ] The IDE surface is usable inside the Godot product flow.
- [ ] Keyboard focus, shortcuts, window resize, fullscreen, and close/reopen behavior are correct.
- [ ] File operations remain inside an approved workspace.
- [ ] The local backend is not reachable from the LAN or public network.
- [ ] The bridge rejects missing/invalid session credentials and malformed messages.
- [ ] Game exit reliably terminates the supervised IDE backend and descendants.
- [ ] The editor can use language services without treating syntax support as execution support.
- [ ] The runtime worker remains separate from the Godot and IDE trusted processes.
- [ ] Resource use, startup latency, and package size meet targets agreed during the spike.
- [ ] License obligations and redistribution terms are recorded for every bundled component.
- [ ] A reproducible automated smoke test and a manual UI test pass.

## 7. Go / no-go outcome

- **GO:** accept Theia as the Code Realm IDE framework and create an implementation ADR with exact pinned versions and packaging choices.
- **CONDITIONAL GO:** use Theia as a supervised companion window, with a clear product decision that the IDE is a linked workspace rather than an in-game panel.
- **NO-GO:** keep the language/runtime contracts and LSP/DAP adapters, but build the minimum custom IDE surface using Monaco. Do not fall back to writing compilers, interpreters, or language servers from scratch.

## 8. References

- Theia architecture: https://theia-ide.org/docs/architecture/
- Composing a custom Theia application: https://theia-ide.org/docs/composing_applications/
- Theia extensions and VS Code compatibility: https://theia-ide.org/docs/extensions/
- Theia FAQ and licensing overview: https://theia-ide.org/docs/faq/
- Theia project: https://projects.eclipse.org/projects/ecd.theia
