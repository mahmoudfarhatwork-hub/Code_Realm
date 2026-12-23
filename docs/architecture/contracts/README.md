# Shared Platform Contracts — P1

These contracts define the boundary between the IDE surface, project workspaces, language adapters, and future execution workers. They are planning interfaces, not proof that any runtime is implemented.

## Files

- schemas/project-manifest.schema.json — portable project/workspace metadata.
- schemas/language-adapter.schema.json — declared language/toolchain capabilities and actual runtime identity.
- schemas/worker-message.schema.json — versioned request/response/event envelope for local IPC.
- schemas/execution-policy.schema.json — default filesystem, network, and resource limits.
- schemas/identity-provider-link.schema.json — server-side provider-to-internal-identity mapping without OAuth tokens.
- schemas/learner-profile.schema.json — minimal profile, accessibility, and private-by-default privacy preferences.
- schemas/progress-event.schema.json — idempotent client learning events; identity and mastery are validated by the server.
- schemas/ctf-attempt-record.schema.json — server-verified CTF result metadata without storing submitted flags or answers.
- schemas/lab-session.schema.json — lab control-plane lifecycle, resource profile, network policy, and expiry.
- schemas/external-provider-connector.schema.json — provider capability and content-rights record for approved integrations.
- examples/default-execution-policy.json — a least-privilege example with workspace-only files, denied network, bounded resources, restricted identity, and process-tree cleanup.

## Core invariants

1. No absolute paths in project manifests. The host assigns the physical workspace root; manifests store only workspace-relative paths.
2. Every language is explicit. language_id and runtime_profile_id identify a language and a pinned compiler/runtime profile.
3. Editor intelligence is not execution. LSP availability, highlighting, or validation cannot mark a language as runnable.
4. Mock is not supported. An adapter with implementation_status "mock" is for protocol tests only. Only an adapter with a verified real compiler/runtime can be marked supported.
5. IPC is versioned and bounded. Every message has a protocol version, message ID, project scope, operation, and bounded JSON payload.
6. No raw privileged shell API. A terminal is a named restricted profile owned by the worker. The game/IDE cannot submit arbitrary executable paths, working directories, or environment blocks.
7. Least privilege. Learner code defaults to workspace-only file access, no network access, bounded process count, memory, CPU, runtime, disk, and output.
8. Providers remain replaceable. Local and hosted execution backends must implement the same public job/result semantics without sharing trust credentials.

## Path safety

The JSON Schema rejects common absolute and traversal forms, but a schema regex is not a filesystem security boundary. The execution host must also canonicalize paths and verify the final resolved path remains under the assigned workspace root. On Windows it must account for drive letters, UNC paths, backslashes, alternate data streams, reserved device names, junctions, and symlinks.

A valid manifest path is a logical name only. Never use it as a host path without worker-side resolution and containment checks.

## Online identity and learner data

- Provider identity is stored as a server-side link to an internal identity/profile. OAuth access tokens, refresh tokens, service-role keys, and client secrets are not fields in these contracts.
- The learner profile contains only display, locale, accessibility, and privacy preferences. It intentionally has no date of birth, identity-document field, or public contact information.
- Privacy defaults are private profile visibility, disabled friend requests, disabled direct messages, and disabled portfolio sharing. JSON Schema `default` values are documentation; the API/database layer must actually apply and test those defaults.
- Progress events carry an idempotency key and a content reference. The backend derives the authenticated profile identity and verifies mastery/rewards; a client event does not authoritatively award XP or badges.
- CTF attempt records contain a submission fingerprint and a server-verified outcome. Raw flags/answers are verified transiently and are not persisted as plaintext in the record.
- Lab session records contain lifecycle/resource/network policy metadata only. Short-lived connection credentials are issued separately, never included in the session record, and revoked at teardown.
- External provider connectors must record the official authorization basis and content rights before they are enabled. `credential_ref` is only an opaque pointer to a server-side secret store, never a token value.

## Project manifest rules

The preflight validator enforces more than basic JSON shape:
- the entry point must be one of the declared project files;
- file paths must be workspace-relative, unique, and free of traversal/drive/UNC/alternate-stream forms;
- optional dependency and curriculum references must have the correct object shape;
- explicit `null` values are rejected where the schema expects an object.

The JSON Schema regex is defense in depth, not the final path boundary. The worker must canonicalize each resolved path and check containment under the project workspace, including Windows junctions, symlinks, reparse points, and alternate path forms.

## Language adapter lifecycle

- `mock`: protocol/testing fixture only. It may advertise editor syntax or language-server capabilities but **must not claim run/build/test/REPL execution**.
- `experimental`: an in-development adapter; not counted as a supported language.
- `supported`: must identify a pinned real compiler/runtime distribution and version, include its SHA-256 digest, and advertise at least one real execution/build/test/REPL capability.

The metadata validator does not prove that a binary is present or trustworthy. The installer/build pipeline must verify the actual downloaded/bundled binary hash, and language acceptance tests must compile/run/test real projects before the adapter is promoted to `supported`.

A language with only syntax highlighting, LSP diagnostics, or a lesson answer checker is not a real supported language.

The shared preflight code in `scripts/platform_contracts.py` validates project manifests, language adapter descriptors, worker messages, and execution policies. It does not enforce operating-system isolation or verify a downloaded executable; those are later runtime and release-pipeline responsibilities.

## Worker protocol

- Initial Windows transport: supervised stdio or a local named pipe.
- Do not expose an unauthenticated TCP listener.
- Do not trust a message merely because it came from the IDE WebView.
- Validate operation allowlists, message size, session ownership, workspace containment, and quotas at the worker boundary.
- The default network policy is deny. Package acquisition, when later approved, must be a distinct controlled workflow and must not grant learner code unrestricted network access.

## Versioning

Breaking changes require a new schema/protocol major version and explicit migration tests. Additive optional fields may be introduced only after compatibility checks. Keep sample fixtures alongside schemas as implementations arrive.

## Current status

The schemas define P1 contracts only. No actual learner-code execution, full terminal, package manager, debugger, remote worker, account service, or cybersecurity lab is implemented by these files.
