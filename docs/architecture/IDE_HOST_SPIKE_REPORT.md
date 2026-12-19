# IDE Host Research — P1 Spike Record

- Reviewed: 2026-12-19
- Status: Research complete; no runtime integration tested yet.
- Recommended experiment: Theia v1.78.0 browser app hosted in Godot WRY v1.0.2 on Windows.
- Decision: Candidate only. Do not add the extension to the production game until the disposable prototype passes.
- Scaffold: `spikes/ide_host/` now contains an isolated temporary-project launcher and a static HTML bridge test. It has not yet been run in a Windows desktop session.

## Findings

### Theia frontend/backend fit

Theia's architecture has a browser frontend and a Node.js backend, communicating through JSON-RPC over WebSockets or HTTP. This fits a local-host design: a small custom Theia browser frontend is served from a supervised Node.js backend and displayed inside a native Godot WebView.

The P1 integration should start with a minimal custom browser application, not a full default installation with every optional extension. The stable release baseline selected for the proof is Theia v1.78.0 (released 2026-12-11); the moving `next` channel is excluded.

### Godot WRY fit

Godot WRY is a Godot 4 extension using the system-native webview:
- Windows 10/11: WebView2 (Chromium).
- macOS: WebKit.
- Linux: WebKitGTK on X11 (marked partially supported in its project documentation).
- Android/iOS: listed as planned, not supported in the current platform table.
- JavaScript and GDScript can exchange messages.
- The WebView supports URL/HTML loading, IPC messages, page-load signals, visibility, focus, resize, and zoom controls.
- The extension is MIT-licensed; WRY is Apache-2.0/MIT.
- The release list identifies v1.0.2 (published 2026-01-14) as the latest published WRY release at the time of review. The pinned archive SHA-256 is `706b407aca47df0626df26997a3e825a49c91985a199cead3d0b75d35fca783c`.

Important UX constraint: the WebView is an OS-native overlay that always renders above the game. Godot cannot draw its own controls or 3D content above it. This is acceptable only for a dedicated full-window IDE mode that pauses gameplay, hides the normal HUD, and restores the game when the IDE closes.

Important packaging constraint: WebView2 availability and user-data directory permissions must be tested on a clean Windows profile. The extension documents that it does not automatically check or install platform dependencies.

### Excluded host option: godot-webview

The addon is not suitable for embedding in Code Realm under its currently published license: its pricing terms explicitly say embedded use is disallowed for the indie and professional license models. It also documents Vulkan/Metal rendering support, whereas the Code Realm project currently uses the Compatibility renderer (OpenGL). Do not add this dependency or change the game renderer merely to accommodate it.

### Secondary alternative: gdCEF

gdCEF is an open-source Chromium Embedded Framework extension for Godot 4 and documents Windows/Linux support. Its own README points out that CEF uses LGPL third-party libraries. That requires a separate dependency and redistribution review and may carry a larger packaged footprint. Keep it as a secondary comparison, not the default.

## Candidate decision matrix

| Criterion | Theia + WRY | Theia Electron companion | Theia + gdCEF |
|---|---|---|---|
| IDE inside Godot window | Yes, as native WebView overlay; must be proven | No, companion window | Potentially; must be proven |
| Windows support | WRY documents Windows 10/11 + WebView2 | Electron desktop target | gdCEF documents Windows |
| Godot renderer dependency | Native overlay approach; still needs runtime test | No embedded renderer bridge | Native CEF/GDExtension; test on current renderer |
| Mobile readiness | WRY addon lists Android/iOS as planned | Separate mobile host required | Separate mobile host required |
| Bridge | WRY IPC supports JS/GDScript messages | Local IPC / named pipe required | gdCEF has JS bindings |
| License review | MIT + Apache-2.0/MIT, plus WebView2 notices | Theia/Electron plus bundled extension licenses | MIT project plus CEF/LGPL third-party review |
| Main risk | Always-on-top overlay and WebView2 lifecycle | Separate-window UX | Size, native builds, and third-party notice obligations |

## Required prototype checks

1. Build a minimal custom Theia browser application and pin exact package versions.
2. Create a disposable Godot 4.8 host project separate from production scenes.
3. Install the exact WRY release artifact; record its checksum and license notices.
4. Load the Theia frontend from a local backend through the WebView.
5. Confirm the page and IDE can exchange versioned JSON messages with Godot.
6. Verify the webview covers the intended area and can be hidden; gameplay must pause while it is visible.
7. Test keyboard, mouse, wheel, modifier keys, focus, high DPI, window resize, fullscreen, and close/reopen.
8. Confirm the backend listens only on loopback and cannot be reached through the LAN interface.
9. Verify backend authentication, origin checks, request size limits, navigation allowlists, and process teardown.
10. Keep Theia's native terminal and task execution disabled; do not let the IDE backend run learner code.
11. Measure installer size, cold startup, idle/active memory, CPU, and interaction latency.
12. Test a clean Windows profile and supported Windows versions.

## Current outcome

- Theia: retained as the full IDE framework candidate. A minimal browser-target manifest is prepared at `spikes/ide_host/theia/package.json`; all direct Theia packages are pinned to 1.78.0, Node.js 24+ is required, and terminal/task/debug/VS Code extension host/VSX marketplace packages are omitted. No lockfile has been generated, and no installation or build has been run. Stage B remains gated on Stage A manual validation.
- Godot WRY: selected as the first Windows in-window host candidate for the spike.
- godot-webview: excluded under its current embedded-use terms and documented renderer requirements.
- gdCEF: retained as a secondary option, subject to CEF licensing and packaging review.
- Production integration: not started and not approved.
- Manual Windows UI validation: still required; headless import or schema tests cannot prove native WebView behavior.

## Sources reviewed

- Theia architecture: https://theia-ide.org/docs/architecture/
- Theia app composition: https://theia-ide.org/docs/composing_applications/
- Theia IDE product/template: https://github.com/eclipse-theia/theia-ide
- Godot WRY source and platform support: https://github.com/doceazedo/godot_wry
- Godot WRY v1.0.2 release: https://github.com/doceazedo/godot_wry/releases/tag/v1.0.2
- Godot WRY setup: https://godot-wry.doce.sh/guide/getting-started.html
- Godot WRY API: https://godot-wry.doce.sh/reference/webview.html
- Godot WRY caveats: https://godot-wry.doce.sh/about/caveats.html
- godot-webview pricing/license: https://godotwebview.com/pages/pricing/
- Godot 4.8 renderer overview: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html
- gdCEF README: https://github.com/Lecrapouille/gdcef
