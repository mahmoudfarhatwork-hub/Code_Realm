# Shared Platform Contracts — P1

These contracts define the boundary between the IDE surface, project workspaces, language adapters, and future execution workers. They are planning interfaces, not proof that any runtime is implemented.

## Files

- schemas/project-manifest.schema.json — portable project/workspace metadata.
- schemas/language-adapter.schema.json — declared language/toolchain capabilities and actual runtime identity.
- schemas/worker-message.schema.json — versioned request/response/event envelope for local IPC.
- schemas/execution-policy.schema.json — default filesystem, network, and resource limits.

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
