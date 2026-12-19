# Code Realm IDE Host Spike — WRY Bridge

**Purpose:** Prove the Windows native WebView and the bidirectional JavaScript/GDScript message bridge before introducing the full Theia IDE.

**This is not the production game and not yet the IDE.** It is an isolated temporary Godot project generated outside the repository. It does not change the game's scenes, renderer, save data, export, or installed files.

## Pinned dependencies

- Godot: 4.8 stable.
- Godot WRY: v1.0.2.
- Release archive: https://github.com/doceazedo/godot_wry/releases/download/v1.0.2/godot_wry.zip
- Expected SHA-256: `706b407aca47df0626df26997a3e825a49c91985a199cead3d0b75d35fca783c`
- WRY add-on license: MIT; WRY dependency: Apache-2.0/MIT.

The launcher verifies the exact archive hash before extracting the extension. It copies only the WRY add-on into a unique temporary project directory.

## Run on Windows

1. Install Godot 4.8 stable.
2. Open PowerShell in the repository root.
3. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\spikes\ide_host\launch_spike.ps1 -GodotPath "C:\Path\To\Godot_v4.8-stable_win64.exe"
```

The script opens a separate window and leaves its temporary project in the Windows TEMP directory for inspection. Closing the window does not affect Code Realm.

When the page appears, press **Send ping** and **Request host info**. The page should receive and display a structured response from GDScript.

## Manual acceptance checklist

- [ ] The WebView opens in the separate spike window.
- [ ] The local HTML page loads without internet access.
- [ ] JavaScript-to-GDScript IPC works.
- [ ] GDScript-to-JavaScript messaging works.
- [ ] The ping request receives the matching response.
- [ ] Keyboard input, mouse click, scroll, and clipboard behave as expected.
- [ ] Resizing the window keeps the WebView aligned.
- [ ] Closing the spike leaves the main game and its save data untouched.
- [ ] Re-running the launcher creates a fresh temporary project and succeeds again.

## Second stage — minimal Theia application

A minimal Theia browser-app dependency manifest is prepared at `theia/package.json`. It pins direct Theia packages and the CLI to v1.78.0 and requires Node.js 24+. It intentionally omits terminal, task execution, debugger, VS Code extension host, and VSX registry packages.

This second stage is **not started** until the WRY Stage A host is manually verified on Windows. The manifest has not been installed or built; there is no package lock yet. See [the Theia spike notes](theia/README.md).

## Known limitations

- This first spike uses static local HTML, not Theia.
- It does not run learner code and has no terminal, debugger, package manager, language runtime, or backend.
- It does not test WebView2 installation on every clean Windows installation.
- WRY's native WebView renders above Godot content. The intended product mode is a dedicated full-window IDE view with gameplay paused.
- Android/iOS need a different WebView host adapter; this Windows spike does not claim mobile support.

## Next step after successful manual validation

Build a minimal custom Theia browser application pinned to a stable Theia release, then load that frontend through the same host. Keep Theia's terminal/task execution disabled until requests are routed through the separate restricted worker design.
