# Technical Architecture Overview

## Status
This is a target architecture, not an implementation report. Provider choices, exact engine version, deployment topology, and data schemas remain open until validated by a vertical slice and cost model.

## System boundaries

### Game client
- Godot-based 3D game, UI, navigation, local interactions, audio/visual presentation, and accessibility.
- Downloads versioned curriculum content and submits authenticated progress events.
- Stores only the minimum local cache needed for responsiveness and recovery.
- Never contains trusted server secrets and never executes arbitrary learner programs with trusted privileges.

### Backend application
- Owns accounts, authorization, profiles, progress, entitlements, content metadata, and APIs.
- Validates every request and derives player identity from the authenticated session, not client-supplied IDs.
- Applies rate limits, quotas, audit logging, and schema/version rules.

### Content platform
- Stores lessons, quests, hints, tests metadata, localization, and release versions.
- Separates authored source from published immutable content versions.
- Supports review, staging, rollback, and compatibility checks.

### Code evaluation platform
- Receives bounded execution jobs, schedules isolated workers, collects structured results, and cleans up job state.
- Has a stricter trust boundary than ordinary application services.
- Cannot access account secrets, other learners' files, or production databases.

### Operations layer
Monitoring, alerting, backups, restore procedures, deployment, migrations, audit retention, and incident response. It needs cost controls and operator runbooks before public launch.

## Logical request flow
1. Client authenticates and receives a scoped session.
2. Client requests versioned content and current progression.
3. Backend checks authorization and returns permitted data.
4. For a code task, client submits a bounded job request.
5. Evaluation service validates and runs it in an isolated environment.
6. Result is normalized; backend records only required outcome and evidence.
7. Client renders feedback and updates local state after an authoritative result.

## Data domains
Identity and account status; player profile and preferences; progress and mastery evidence; quest state and save checkpoints; content versions and localization; portfolio metadata and artifacts; subscription entitlement references; safety reports; and operational telemetry with retention limits.

Keep payment card data out of the game backend wherever possible by using a compliant provider's hosted flow or tokenized references.

## Architectural requirements
- Explicit service ownership and API contracts.
- Server-side authorization and input validation.
- Versioned content and data migrations.
- Idempotent retryable progress operations.
- Conflict-aware sync and recoverable saves.
- Observability without leaking secrets or unnecessary personal data.
- Rate limits, quotas, abuse controls, and graceful degradation.
- Backups with tested restores, not merely successful backup jobs.

## Initial implementation strategy
Start with a local Godot prototype and mocked service boundaries. Introduce backend services when the vertical slice proves required contracts. Build code evaluation separately from the game engine.

## Open decisions
Launch platforms and hardware; Godot version and renderer; backend framework and host; identity provider; database and object storage; execution worker technology and runtimes; analytics/observability; multiplayer; and payment systems.

Each decision needs an ADR covering constraints, alternatives, security, cost, and reversal strategy.
