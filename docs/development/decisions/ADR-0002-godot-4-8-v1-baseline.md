# ADR 0002: Godot 4.8 as the V1 Engine Baseline

- **Status:** Accepted for the V1 foundation branch; runtime validation pending.
- **Date:** 2026-12-14
- **Decision owners:** Project maintainers.

## Context
The supplied V1 scene files use Godot 4 scene format, but the archive did not include a project file or record the exact editor/runtime version. The repository rules require executable projects to pin their engine version.

## Decision
Pin the V1 project metadata to **Godot 4.8 stable** and use GDScript. Use the Compatibility renderer for this initial prototype. The selected version was the latest stable release on 2026-12-14; Godot's official release archive lists 4.8 stable as released on 2026-12-10.

## Consequences
- `project.godot` declares the 4.8 feature baseline and Compatibility renderer.
- V1 must be imported and tested with the pinned engine before it is considered runnable.
- No add-ons or external runtime packages are introduced in this foundation pass.
- Android export templates, SDK setup, export presets, and device tests remain separate acceptance work. Do not commit local SDK paths, signing keys, or certificates.

## Revisit this decision if
The agreed minimum hardware or target platform cannot run the prototype reliably, or a verified engine regression blocks V1. Any change must include an upgrade/migration check and a reproducible test result.
