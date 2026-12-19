# IDE Adoption Decision — Theia + Native Godot WebView

- **Status:** Theia is the leading IDE framework candidate. Godot WRY is the leading Windows embedding candidate. Neither is approved for production until the integration spike passes.
- **Date:** 2026-12-19
- **Decision gate:** P1 IDE host spike.
- **Scope:** Windows desktop first. Mobile uses a separate host adapter later.

## 1. Decision

Code Realm should reuse an extensible IDE framework and a proven browser-host bridge rather than implement a complete IDE or compiler ecosystem from scratch.

The leading combination to test is:

1. **Eclipse Theia Platform** — the custom IDE application and its editor/workspace ecosystem.
2. **Godot WRY** — the native WebView host inside the Godot application on Windows.
3. **Theia browser backend** — a separate supervised Node.js process that serves the browser frontend to the WebView.
4. **Language worker supervisor** — a separate trust domain for real compilers/interpreters and untrusted learner programs.

This is a technical candidate, not a claim that the components have already been integrated.

## 2. Candidate comparison

| Candidate | Strengths | Limitations | Position |
|---|---|---|---|
| **Theia Platform + Godot WRY** | Theia provides a customizable IDE; WRY hosts native WebView2 in Godot and supports JavaScript/GDScript messaging; both have published open-source licensing. | WRY is Windows/macOS/Linux X11 today; Android/iOS support is still planned. Its WebView is a native overlay that always appears above the game, so Godot controls cannot be rendered on top while it is visible. | **First Windows integration spike.** |
| Theia Electron companion window | Uses Theia's documented desktop packaging path; easier fallback if native in-window embedding is unstable. | The IDE appears in a separate window rather than as an in-game panel; lifecycle, focus, and window coordination need work. | Fallback A. |
| Monaco + Godot WRY | Lighter editor frontend; WebView host still reusable. | Monaco alone is not a full IDE; Code Realm would still need workspace explorer, terminals, debugging, language services, package workflows, and extension management. | Fallback B if Theia is too heavy. |
| gdCEF + Theia browser app | Full Chromium Embedded Framework in Godot; Linux and Windows support; GDExtension approach. | Larger Chromium dependency footprint; CEF and third-party LGPL notices/obligations require careful packaging review and testing. | Secondary host alternative if WRY cannot meet product needs. |
| godot-webview + Theia | Offers Chromium-based HTML rendering in Godot. | Its published indie/professional license says embedded use is disallowed; its documented rendering drivers are Vulkan and Metal, while Code Realm currently uses the Compatibility renderer. | **Do not use for Code Realm embedding.** |
| Full Visual Studio / VS Code desktop app | Mature standalone tools. | Not a practical in-process Godot control; external-window workflow weakens the integrated learning experience. | Do not embed the full desktop application. |

## 3. Why Theia

The Theia Platform is designed for both browser and desktop applications. Its architecture separates a browser-rendered frontend from a Node.js backend, communicating through JSON-RPC over WebSockets or HTTP. This allows Code Realm to host a custom browser-based Theia frontend while supervising the backend as a separate local process.

The Theia IDE product repository is a useful reference and packaging template, but the P1 spike should begin with a **custom minimal Theia browser application**, not blindly bundle the entire stock IDE and every extension.

Theia is not a language runtime:
- It does not automatically bundle Python, Java, C/C++, .NET, Node.js, PHP, Go, Rust, or their build tools.
- Syntax highlighting and language-server diagnostics do not prove that a language can execute or build real projects.
- The default terminal must not expose an unrestricted host shell to learners.
- The built-in terminal, package install, debugger, and task capabilities must remain disabled or replaced until they route through the restricted worker interfaces.

## 4. Why Godot WRY is the first host to test

Godot WRY documents:
- Windows 10/11 support using WebView2;
- a native WebView node that can load a URL or local HTML;
- JavaScript-to-GDScript and GDScript-to-JavaScript message exchange;
- page load signals, focus, visibility, resize, and zoom controls;
- MIT licensing for the extension, with WRY under Apache-2.0/MIT;
- a stable 1.x release line, with v1.0.2 listed as the latest release at the time of review.

Important caveat: WRY's WebView is an OS-native UI element that always renders on top of the game. Godot cannot draw UI or 3D content over it. For Code Realm this is acceptable only if opening the IDE becomes a dedicated full-window work mode: pause gameplay, hide the game HUD, show the WebView, then restore the world on exit.

Different platforms use different browser engines. Windows uses WebView2, macOS uses WebKit, and Linux support is X11/WebKitGTK. Android/iOS support is not currently listed as available. Therefore the host layer must be replaceable; a later mobile implementation must use a distinct native host adapter.

WebView2 runtime presence, version, user-data directory, installation permissions, keyboard/focus behavior, and clean-install behavior must be tested. Do not assume it is present or correctly configured on every supported Windows machine.

## 5. Excluded host option: godot-webview

The addon is not suitable for embedding in Code Realm under its currently published license: its pricing terms explicitly say embedded use is disallowed for the indie and professional license models. It also documents Vulkan/Metal rendering support, whereas the existing game uses Godot's Compatibility renderer (OpenGL). Do not add this dependency or change the game renderer merely to accommodate it.

## 6. Proposed process and trust boundaries

```text
Godot game process (trusted)
  ├─ Game, quests, progress presentation
  ├─ WRY WebView host (UI only)
  │      └─ Theia browser frontend
  ├─ IDE process supervisor
  │      └─ Theia Node.js backend (local, restricted service)
  └─ Language worker supervisor
         └─ Separate OS-restricted runtime processes
                └─ Learner code (untrusted)
```

- The Theia backend must bind only to loopback; never expose its port on the LAN or public interfaces.
- Use a random per-launch session secret, short-lived local session, strict origin/navigation allowlist, and validated message schemas.
- Shut down the Theia backend and all descendants when the IDE closes or the game exits.
- Keep the Theia backend, browser frontend, and language execution worker separate.
- Learner code must never execute in Godot, the Theia backend, a trusted CI runner containing secrets, or another learner's workspace.
- Do not enable an unrestricted terminal. A later terminal must use a project-scoped, OS-restricted worker profile.
- Do not place Supabase secrets, Google OAuth client secrets, provider API tokens, or host credentials in the IDE or learner workspace.

## 7. Disposable P1 spike

The prototype must live outside the production game's scenes and runtime. It should:

1. Start a minimal Theia browser app with a local Node.js backend.
2. Create a Godot 4.8 test shell that hosts the frontend through Godot WRY.
3. Prove same-window entry/exit and full-window WebView behavior.
4. Test keyboard focus, mouse wheel, modifiers, resize, high-DPI behavior, fullscreen, and close/reopen.
5. Prove bidirectional JSON messaging between Godot and the web UI.
6. Open, edit, save, close, and reopen a multi-file workspace.
7. Test editor LSP diagnostics using a language server, while keeping terminal/run/debug actions disabled.
8. Validate that the local backend is loopback-only and that invalid session tokens, origins, messages, and paths are rejected.
9. Confirm backend and child-process teardown on normal close, crash, and forced termination.
10. Package the spike on Windows and test on a clean profile with no manually preconfigured WebView2 data directory.
11. Record installed size, startup time, idle/active memory, CPU, and input latency.
12. Review the licenses and notices of Theia, WRY, WebView2, language tooling, and every bundled extension.

The first UI proof must not execute learner-supplied code. A separate harmless worker lifecycle proof may be used for process supervision, but execution isolation is a later security gate.

## 8. Acceptance gates

Theia + WRY may be adopted for the Windows IDE only if:
- [ ] The WebView is genuinely hosted in the Godot window, not an external browser.
- [ ] IDE open/close preserves the correct game state and restores controls.
- [ ] The overlay limitation is acceptable and documented in UX.
- [ ] Keyboard, mouse, focus, high-DPI, resize, and fullscreen tests pass.
- [ ] Theia frontend and backend start and stop reliably.
- [ ] The backend is loopback-only with per-launch authentication and strict request validation.
- [ ] No arbitrary learner code or unrestricted terminal runs in the IDE/backend process.
- [ ] A multi-file workspace can be edited and persisted.
- [ ] Resource and startup targets are met on agreed minimum Windows hardware.
- [ ] Offline operation works for bundled IDE assets and approved local tools.
- [ ] Runtime dependencies and license notices are complete.
- [ ] Automated checks and manual Windows UI checks pass.

## 9. Go / no-go

- **GO:** adopt Theia Platform + Godot WRY for Windows after the complete spike passes.
- **CONDITIONAL GO:** use Theia's Electron desktop packaging as a supervised companion window if native WebView overlay behavior or lifecycle fails.
- **NO-GO for Theia:** use Monaco with the same WRY/companion host, while continuing to reuse LSP, DAP, and actual runtime tools.
- **NO-GO for WRY:** evaluate gdCEF or a companion window; do not use godot-webview under its current embedded-use terms.

## 10. References

- Theia architecture: https://theia-ide.org/docs/architecture/
- Theia browser application composition: https://theia-ide.org/docs/composing_applications/
- Theia IDE product/template: https://github.com/eclipse-theia/theia-ide
- Godot WRY source and platform support: https://github.com/doceazedo/godot_wry
- Godot WRY getting started: https://godot-wry.doce.sh/guide/getting-started.html
- Godot WRY API: https://godot-wry.doce.sh/reference/webview.html
- Godot WRY caveats: https://godot-wry.doce.sh/about/caveats.html
- gdCEF: https://github.com/Lecrapouille/gdcef
- godot-webview license model: https://godotwebview.com/pages/pricing/
- Godot 4.8 renderer overview: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
