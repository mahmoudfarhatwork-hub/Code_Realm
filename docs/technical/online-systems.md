# Online Systems

## Goals
Provide reliable identity, progression, and content delivery without making the client authoritative for sensitive state.

## Accounts and sessions
- Use a supported authentication mechanism with secure session lifecycle and recovery.
- Apply server-side authorization to every private resource.
- Support account deletion and privacy requests through documented processes.
- Avoid collecting birth dates or identity documents unless a reviewed legal and product requirement truly needs them.
- Keep provider credentials on the server side.

## Progress and saves
- The server is authoritative for validated mastery and entitlements.
- Client progress events should be idempotent and carry stable identifiers.
- Support offline-tolerant play where appropriate, with a visible pending-sync state.
- Define conflict rules for simultaneous sessions; never silently overwrite newer verified progress.
- Version save formats and test migrations.
- Preserve drafts and autosave user work where feasible.

## Content delivery
- Publish immutable content versions with locale and compatibility metadata.
- Cache public lesson content safely.
- Separate content rollout from binary rollout where possible.
- Support rollback to a known-good content release.

## Multiplayer and community (future)
Do not treat multiplayer as required for the first vertical slice. Before enabling social systems, deliver privacy-safe profiles, age-appropriate defaults, reporting, blocking, moderation queues, rate limits, escalation procedures, community standards, and incident response.

Public or private chat should not ship by default merely because networking exists. Any communication feature needs an explicit safety case.

## Resilience and operations
- Define service health, dependency health, and user-facing degraded states.
- Retry transient failures with bounded backoff and idempotency.
- Use queues for work that should not block interactive requests.
- Document backups, restore objectives, key rotation, incident response, and service ownership.
- Introduce quotas and alerts before services can incur uncontrolled cost.

## Acceptance checks
Test authentication/recovery; cross-account authorization; sync retries, conflicts, disconnects, and migrations; content rollback; rate limits; abuse monitoring; and incident procedures.
