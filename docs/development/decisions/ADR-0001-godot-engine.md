# ADR 0001: Godot as the Current Game Engine Direction

- **Status:** Accepted as the current project direction; implementation version is not yet pinned.
- **Date:** 2026-12-14
- **Decision owners:** Project maintainers.

## Context
Code Realm is planned as a stylized 3D educational RPG. The project begins with no development budget and needs an engine for 3D scenes, UI, input, scripting, iteration, and export to intended platforms.

## Decision
Use Godot for the game client. Use GDScript for engine-side gameplay and interface logic unless a documented technical requirement justifies another supported language.

This decision does not mean the game engine will execute learner-submitted code. Learner code belongs in a separately designed, isolated evaluation service.

## Rationale
- Open-source availability aligns with the initial zero-budget constraint.
- Scene-based workflows support modular world and gameplay development.
- Built-in scripting and UI tools support prototyping without engine licensing costs.
- This matches the current product vision and user-approved direction.

## Consequences
- Validate 3D performance, renderer compatibility, platform export, accessibility, and content-pipeline needs with a vertical slice.
- Pin the exact Godot version, renderer, plugins, and supported platforms before implementation depends on them.
- Review plugin and asset licenses.
- Maintain testable boundaries between Godot client systems and remote services.

## Revisit this decision if
Required platform support or performance targets cannot be met; a validated production requirement cannot be implemented reliably; or evidence about cost, staffing, tooling, or maintenance materially changes the trade-off.

Any reconsideration must include a migration cost estimate and a comparison against the existing prototype.
