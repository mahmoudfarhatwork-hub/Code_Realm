# Code Realm — Platform Architecture

- **Status:** Proposed target architecture; not an implementation report.
- **Date:** 2026-12-19
- **Related:** [IDE adoption decision](IDE_ADOPTION_DECISION.md), [P1 foundation plan](P1_FOUNDATION_PLAN.md), [release map](../roadmap/RELEASE_MAP_V1_V50.md).

## 1. Design goals

Code Realm must support a game, a genuine multi-language development environment, structured learning paths, cloud-connected profiles, controlled training labs, and optional third-party learning integrations without requiring a rewrite for each new capability.

The platform should:
- preserve Godot as the game client;
- reuse a mature IDE framework where integration and licensing checks pass;
- execute each supported language with its real runtime/compiler;
- isolate learner code from the game, the host OS, other learners, and production credentials;
- make identity, storage, language runtimes, and lab infrastructure replaceable behind versioned interfaces;
- support offline-tolerant play and explicit synchronization;
- minimize personal data and keep private learning work private by default.

## 2. Logical architecture

```text
                           CODE REALM
+----------------------------------------------------------------+
| Godot Game Client                                              |
| Worlds | Quests | Mentors | Learning UI | Local Profile Cache  |
+------------------------------+---------------------------------+
                               |
                     Versioned Client APIs
                               |
+------------------------------v---------------------------------+
| Platform API / Service Boundary                                |
| Identity | Profiles | Progress | Content | Portfolio           |
| Challenges | Lab Sessions | Entitlements | Integration Broker  |
+-----------+-------------------+--------------------+------------+
            |                   |                    |
      Identity Provider    Content/Progress      Connector Hub
      (Supabase planned)    Store + Storage      (official access)
            |                   |                    |
            +-------------------+--------------------+
                               |
+------------------------------v---------------------------------+
| Learning and Practice Services                                 |
| Curriculum Engine | Assessment | CTF Engine | Lab Orchestrator |
+------------------------------+---------------------------------+
                               |
+------------------------------v---------------------------------+
| IDE / Workbench Surface                                        |
| Theia candidate | Workspace | LSP | DAP | Terminal UX | Files   |
+------------------------------+---------------------------------+
                               |
+------------------------------v---------------------------------+
| Execution and Lab Isolation                                    |
| Local Worker Supervisor | Language Runtimes | Ephemeral Labs   |
| Per-job Workspace | Resource Limits | Network Policy | Cleanup |
+----------------------------------------------------------------+
```

This is a logical map. It does not require every box to run as a separate cloud microservice. Early releases should use the smallest deployable arrangement that preserves the trust boundaries.

## 3. Component responsibilities

### 3.1 Godot game client

Owns the 3D experience, navigation, quests, mentor interactions, learning presentation, local state cache, and integration points that open the workbench or a learning activity.

It is not authoritative for account ownership, entitlements, competitive scores, cloud progress, or lab permissions. It must not execute learner source code inside the Godot process.

### 3.2 IDE / Workbench

A dedicated IDE surface provides editing, project files, diagnostics, terminal presentation, debugging controls, and language tools. Theia is the first candidate for a feasibility spike; see the separate decision record.

The IDE must not own the policy for executing untrusted programs. It sends bounded execution requests to the worker supervisor using a versioned protocol.

### 3.3 Workspace service

Each learner project has a stable project identifier, language/runtime profile, workspace root, manifest, dependency metadata, and save/restore policy.

Path operations must be scoped to the active workspace. No default access to the user's home folder, arbitrary host paths, application secrets, or other learner workspaces is permitted.

### 3.4 Language adapter system

Each language adapter declares:
- language and adapter protocol versions;
- actual compiler/runtime and pinned version;
- file/project conventions;
- run/build/test commands or APIs;
- diagnostic mapping;
- formatter/linter and language-server integration, when available;
- debugger adapter and supported capabilities;
- package/dependency manager and lockfile behavior;
- offline behavior and permitted network requirements;
- resource profile and security restrictions.

A syntax highlighter or lesson validator alone does not qualify as a working language adapter.

### 3.5 Execution supervisor

The supervisor starts, monitors, limits, and terminates worker processes. The first desktop implementation is a local Windows worker. A hosted execution backend can be added later behind the same job contract, but must have its own queue, tenant isolation, authentication, quotas, monitoring, and security review.

Use OS-enforced restrictions. Process-tree limits and filesystem/network isolation are separate requirements; a process timeout is not a sandbox.

### 3.6 Platform API and data services

The server owns private account data, validated progress, content versions, project metadata, and challenge results. It validates the identity from the authenticated session and never trusts a client-provided user identifier as proof of ownership.

Supabase is the current planned first backend candidate for Auth and Postgres-backed data. It is not configured by this architecture change. Provider choice and schema must be confirmed before implementation.

### 3.7 Lab orchestration

A future Lab Orchestrator creates, observes, expires, and destroys training environments. It does not share production credentials with lab workloads. Lab workloads must be isolated from the game client and from one another.

### 3.8 External integration broker

Third-party providers are integrated through independent connectors. A connector can support one or more explicit capabilities: link-out, SSO, account linking, official API access, classroom enrollment, progress exchange, event registration, or licensed content embedding.

A connector must not scrape private pages, copy course/room content, reuse a user's credentials, or bypass provider access controls.

## 4. Core data domains

The initial data model should be designed around distinct domains rather than one oversized player table:

| Domain | Example records | Ownership / authority |
|---|---|---|
| Identity | provider identity, account status, session references | Auth provider; server validates every request |
| Profile | display name, avatar choice, locale, accessibility preferences | One learner; private by default |
| Progress | idempotent progress events, mastery evidence, completion state | Server-validated; local queue may be pending |
| Projects | project metadata, language/runtime, file manifest, artifact references | Project owner; private unless explicitly shared |
| Content | course, path, lesson, localization, release version | Published immutable content |
| Challenges | challenge definition, version, hints, attempt and result metadata | Challenge service; result verification is server-side |
| Labs | lab template, session, lease, resource usage, teardown status | Lab service; isolated per session |
| Integrations | provider ID, external account reference, consent, granted scopes | Connector broker; credentials kept server-side where applicable |
| Portfolio | artifact metadata, evidence, sharing choice | Learner-controlled |
| Operations | service events, security audit, cost and health metrics | Restricted operators; retention-limited |

These are conceptual domains, not approved SQL tables or migrations.

## 5. Identity and Supabase boundary

The planned integration is:
- use Supabase Auth for the first hosted identity provider after a dedicated implementation review;
- enable Google OAuth through the documented native-app/system-browser flow appropriate to Windows and later mobile targets;
- keep an internal identity abstraction so a provider can be replaced without changing every game feature;
- create a separate profile record keyed to the authenticated subject;
- keep learner progress and project ownership policies server-enforced;
- use publishable client configuration only; never ship a Supabase secret or service-role key in Godot, the IDE, an installer, or a public repository;
- enable and test Row Level Security on every table exposed to client roles;
- do not use user-editable profile metadata as an authorization source;
- define session recovery, revocation, account deletion, data export, and data-retention behavior before launch.

OAuth callbacks for desktop and mobile need explicit redirect/deep-link registration and tests. Do not put client secrets in the game binary.

No Supabase project, Google OAuth client, credentials, database schema, or production endpoint is created by this document.

## 6. Synchronization and offline behavior

- Local actions receive stable event identifiers so retries are idempotent.
- Pending local progress is visually distinct from server-confirmed progress.
- The server validates mastery and rewards; the client is a presentation layer.
- Conflicting edits to the same project or save must be surfaced or merged through an explicit policy, never silently overwritten.
- Content releases are immutable and include compatibility metadata.
- Save and project formats are versioned, with migration and rollback tests.

## 7. Security boundaries

| Boundary | Required control |
|---|---|
| Game client → platform API | Authenticated HTTPS, server authorization, validation, quotas |
| IDE → worker supervisor | Local authenticated IPC, versioned schema, bounded requests |
| Worker → host OS | Restricted identity/container, workspace-only filesystem grants, resource limits |
| Worker → network | Deny by default; controlled package retrieval only when explicitly allowed |
| Lab → host/cloud services | Separate network, no production secrets, no unapproved egress |
| Connector → external provider | Approved scopes, provider terms, secret storage, rate limits |
| Learner → shared features | Private defaults, access checks, reporting/moderation before social release |

Threat models must be revisited when execution, uploads, public sharing, team labs, payments, analytics, or social features are introduced.

## 8. Observability and cost

Every hosted capability needs a service owner, budget/usage ceiling, health signals, bounded retries, quotas, and a user-facing degraded state. Track service reliability and learning outcomes without collecting unnecessary personal or source-code content.

## 9. Implementation sequencing

1. P1: prove the IDE integration route and freeze language/workspace/worker contracts.
2. P2/V3: implement the real Python workbench against those contracts.
3. V4: add more real language adapters.
4. V5–V6: deliver CS/networking and practical specialization foundations.
5. V7–V10: expand game/mobile and add hosted identity/progression when ready.
6. V11 onward: add CTFs, isolated labs, external connectors, and the wider learning ecosystem.

## 10. Open decisions

- Theia in-process WebView2 embedding versus a companion IDE window.
- The exact Windows WebView2/Godot bridge and packaging model.
- First language/runtime versions and their licensing/redistribution obligations.
- Local versus hosted execution for each class of task.
- Supabase project region, plans, data location, retention, and operational ownership.
- Whether each external training provider permits SSO, API data exchange, embeds, or course licensing.
- Virtual machine/container strategy and its cost model for multi-OS labs.

Each decision requires an ADR or an approved change to this document.
