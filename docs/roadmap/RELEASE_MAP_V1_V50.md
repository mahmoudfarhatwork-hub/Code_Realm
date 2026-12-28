# Code Realm — Long-Term Release Map (V1–V50)

- **Status:** Planning baseline; scope may be split or resequenced through reviewed decisions.
- **Date:** 2026-12-19
- **Authority:** This document is the active V2+ sequencing map. The existing V1 acceptance criteria remain in `ROADMAP.md`; the older V2–V5 mapping there is retained as historical context and is superseded where its order conflicts with this map.

## Product direction

Code Realm is intended to grow from an Arabic-first 3D programming-learning game into a broad technology-learning platform. It will combine guided learning, a real multi-language development environment, practical projects, computer science and networking, cloud-connected learner profiles, and controlled virtual laboratories.

The product is **not capped at V5 or V10**. V50 is a planning horizon, not a deadline or a promise that each numbered release contains a fixed amount of work. A release is approved only after its acceptance gates, security review, documentation, and regression tests pass.

## Current state and work queue

| Area | State |
|---|---|
| V1 Windows build | Release candidate produced; automated CI passed. |
| V1 manual gameplay trial | Deferred by the user. No gameplay-feedback fixes will be triaged until the user returns test observations. |
| Next active work | P1 shared platform foundation: architecture, IDE feasibility, language/runtime contracts, workspace model, and lab/cloud boundaries. |
| Theia adoption | Candidate only. It is not adopted until the Godot integration spike passes. |
| Supabase / Google sign-in | Planned; architecture only at this stage. No live project, keys, schema, or OAuth provider is being configured in P1. |
| Cybersecurity labs and CTFs | Long-term planned capabilities. The first design target is isolated, fictional, resettable training environments. |

## Release sequence

### Foundation and programming

| Release | Focus | Main outcomes | Gate |
|---|---|---|---|
| **V1** | Windows game foundation | A stable Windows learning loop, initial world, mentor interaction, beginner lessons, local progression, installer. | User manual trial plus documented acceptance checks; fix only after feedback is received. |
| **V2** | Shared development-platform foundation | Integrated IDE feasibility decision; editor/workspace contracts; language adapters; terminal/debug/test/package interfaces; worker protocol; security boundaries. | IDE integration proof, versioned contracts, workspace tests, and no learner code running in the trusted Godot process. |
| **V3** | Real Python environment | Bundled CPython, isolated worker, files/projects, real output/errors, persistent REPL, restricted terminal, environments/packages, debugger and tests. | All Python Workbench definition-of-done and isolation tests pass. |
| **V4** | Additional real languages | JavaScript/TypeScript, C/C++, Java, C#, SQL, PHP, Go, Rust, and other prioritized languages, each with real runtimes/toolchains and tested adapters. | Each language independently passes compile/run, diagnostics, package, test, and workspace acceptance applicable to that language. |
| **V5** | Computer science and networking | Algorithms, data structures, complexity, Git, testing, operating systems, databases, TCP/IP, DNS, HTTP(S), TLS concepts, routing, troubleshooting, and network fundamentals. | Prerequisite graph and practical assessments pass review; no simulated concept is labeled a live system. |
| **V6** | Practical development specializations | Web, backend/API, full-stack, desktop, mobile, game development, databases, automation, data engineering, AI/ML, cloud and DevOps paths. | Each path has prerequisites, project outcomes, tests/rubrics, and a portfolio artifact. |
| **V7** | Game-world and learning-content expansion | More authored regions, meaningful quests, mentors, projects, world progression, save migration, and content delivery. | Regions and quest chains are independently playable and progression-safe. |
| **V8** | Mobile adaptation | Android first, then iOS; touch interaction, responsive UI, app lifecycle, local storage, offline handling, and cross-device compatibility. | Real-device, lifecycle, performance, accessibility, and save-migration tests pass. |

### Identity and connected learning

| Release | Focus | Main outcomes | Gate |
|---|---|---|---|
| **V9** | Identity and accounts | Provider-neutral identity boundary, account lifecycle, Supabase Auth integration, Google sign-in, profile and preferences. | OAuth callback, session recovery/revocation, privacy, account deletion, and cross-account authorization tests pass. |
| **V10** | Cloud learning profile | Server-authoritative progression, sync/conflict handling, project metadata, versioned content delivery, backup/restore, and usage quotas. | Offline/online conflict, idempotency, ownership/RLS, recovery, and cost-control tests pass. |

### Cybersecurity learning and controlled ranges

| Release | Focus | Main outcomes | Gate |
|---|---|---|---|
| **V11** | CTF platform foundation | Versioned challenge catalogue, hints, submissions, flags, scoring, attempt history, and instructor-authored challenge metadata. | Server-side result verification, replay protection, challenge isolation, and abuse controls pass. |
| **V12** | Security fundamentals | Security concepts, safe lab rules, threat modeling, secure coding, identity, access control, and networking security foundations. | Curriculum review and safe-lab orientation are complete. |
| **V13** | Blue Team and SOC | Synthetic logs, alert triage, SIEM-style dashboards, event correlation, detection reasoning, and incident workflows. | Exercises use generated/sanitized data and provide reproducible expected outcomes. |
| **V14** | Digital forensics and incident response | Synthetic evidence sets, timelines, log analysis, case notes, incident handling, and reporting. | Evidence provenance, privacy, and assessment integrity are tested. |
| **V15** | Web and application security labs | Fictional websites, mock APIs, test accounts, sample databases, and intentionally designed training scenarios. | Targets are isolated and fictional; no connection to real third-party systems is required. |
| **V16** | Red Team and penetration-testing education | Authorized assessment methodology and controlled simulations against Code Realm-owned training targets. | A lab authorization boundary, target allowlist, isolation, reset, and audit trail are mandatory. |
| **V17** | Network and system cyber range | Simulated networks, routers, services, Linux/Windows training instances, and resettable scenarios. | Network segmentation, per-lab resource caps, and no unintended route to real networks. |
| **V18** | Cloud and container security labs | Simulated cloud resources, identity policies, container configuration, secrets-handling exercises, and defensive validation. | No learner access to production cloud accounts, credentials, or shared host secrets. |
| **V19** | Safe malware-analysis education | Static, non-executing analysis of curated harmless samples or synthetic artifacts; indicators and behavior interpretation. | No live malware execution on learner devices; all datasets and exercises reviewed. |
| **V20** | Integrated security exercises | Purple-team scenarios, coordinated detection and validation, complete incident reports, and advanced cyber-range missions. | End-to-end replayable scenarios, role separation, and audited lab teardown. |

### External learning platforms, teams, and ecosystem

| Release | Focus | Main outcomes | Gate |
|---|---|---|---|
| **V21** | External learning connectors | Optional connections to third-party training providers such as TryHackMe, Hack The Box, and CyberTalents where official integration or permission exists. | Provider permission, API/SSO terms, content license, privacy review, and failure handling are documented. |
| **V22** | Classroom and learning-system integration | Instructor cohorts, class rosters, learning assignments, and standards-based LMS integrations where supported. | Institution-level access control, learner consent, data minimization, and auditability pass. |
| **V23** | Team learning | Private cohorts, cooperative labs, group projects, and team challenge rooms. | Moderation, reporting, blocking, privacy defaults, and abuse response are operational. |
| **V24** | CTF competitions | Scheduled events, teams, scoreboards, event rules, and verified scoring. | Server-authoritative scoring, anti-replay controls, event isolation, and incident procedures pass. |
| **V25** | Partner content catalogue | Licensed courses, labs, events, and learning references from external providers. | Every external item has a documented right to display, link, embed, or distribute it. |
| **V26** | Project portfolio | Versioned learner projects, evidence, test reports, explanations, and shareable portfolio views. | Explicit sharing controls, private-by-default projects, and deletion/export paths. |
| **V27** | AI learning assistant | Contextual explanations, hints, guided review, and curriculum-aware help. | Responses are evaluated for accuracy, age-appropriate behavior, privacy, and non-disclosure of assessment answers where inappropriate. |
| **V28** | Advanced project tracks | Larger end-to-end builds, architecture reviews, deployment exercises, and cross-language projects. | Project rubrics and reproducible evaluation are published. |
| **V29** | Teacher and mentor tools | Cohort progress, assignment creation, feedback, and learning support. | Role-based permissions, audit logs, and student-data protections pass. |
| **V30** | Content authoring | Authoring and review tools for lessons, worlds, labs, hints, translations, and assessments. | Draft/review/publish workflow, versioning, rollback, and content-safety checks work. |

### Advanced platform capabilities and scale

| Release | Focus | Main outcomes | Gate |
|---|---|---|---|
| **V31** | Curriculum graph | Prerequisites, skill maps, adaptive sequencing, and mastery evidence across specialties. | Every dependency and mastery rule is inspectable and testable. |
| **V32** | Transparent assessment | Rubrics, practical assessments, verified completion records, and certificates only where criteria are meaningful. | Assessment integrity and certificate claims are independently reviewed. |
| **V33** | Extension ecosystem | Versioned language, editor, curriculum, lab, and integration extensions. | Extension permissions, provenance, compatibility, and update policy are enforced. |
| **V34** | Learner-created projects | Templates and guided project creation across supported development environments. | Workspace isolation and clear ownership/export rules are preserved. |
| **V35** | Advanced governed labs | More complex but controlled environments, reusable templates, snapshots, and scenario orchestration. | Resource quotas, network policy, auditability, and automated cleanup pass. |
| **V36** | Offline and cross-device parity | Resilient learning, sync queues, project portability, and parity across supported devices. | Conflict recovery and device migration tests pass. |
| **V37** | Accessibility and localization | More languages, accessible navigation, captions, keyboard workflows, and technical vocabulary localization. | Accessibility audits and language review pass. |
| **V38** | Reliability operations | Monitoring, backups, restore drills, incident playbooks, dependency tracking, and release rollback. | Restore and incident simulations pass. |
| **V39** | Scale and performance | Capacity management, efficient content delivery, worker scheduling, and cost forecasting. | Load, security, and budget limits are validated. |
| **V40** | Platform governance | Policy, extension review, content moderation, integration approvals, and lifecycle management. | Governance processes are documented and exercised. |
| **V41** | Emerging language/tooling tracks | Add languages and toolchains based on demand and maintainability. | Each addition uses the same real-runtime acceptance standard. |
| **V42** | Secure software engineering | Deeper secure design, code review, dependency management, and assurance workflows. | Every exercise remains within owned or explicitly authorized environments. |
| **V43** | Advanced data and AI | Advanced data workflows, model evaluation, MLOps concepts, and responsible AI projects. | Reproducibility, data rights, privacy, and evaluation quality pass. |
| **V44** | Systems engineering | Advanced OS, distributed systems, architecture, performance, and reliability paths. | Labs are reproducible and resource-bounded. |
| **V45** | Simulation studio | A reusable authoring system for fictional websites, APIs, networks, services, and training data. | Created environments inherit isolation and review requirements. |
| **V46** | Unified learner identity and portfolio | Consistent progress, projects, and achievements across supported platforms. | Ownership, export, deletion, and conflict recovery pass. |
| **V47** | Institutional deployments | Configurable private cohorts, institution policies, and managed learning spaces. | Tenant isolation, compliance review, and administrative auditability pass. |
| **V48** | Moderated learning community | Carefully scoped knowledge sharing, collaboration, and community contributions. | Moderation staffing, reporting, appeals, and privacy safeguards are ready. |
| **V49** | New provider and technology integrations | Additional approved services, platforms, and tools through replaceable connectors. | Each connector passes provider terms, security, privacy, and reliability review. |
| **V50** | Ecosystem consolidation | End-to-end quality, portability, documentation, governance, and long-term maintainability across the platform. | A full product, security, learning, accessibility, privacy, and operations audit passes. |

## Cross-release architecture rules

1. **One platform, replaceable providers:** Godot, IDE, language runtimes, identity, storage, lab infrastructure, and external providers communicate through versioned contracts.
2. **Real means real:** a language is not complete because a lesson checker or syntax-colored editor exists. It needs the actual runtime/compiler and testable execution behavior.
3. **Separate trust domains:** the game client, IDE process, learner-code worker, cloud API, and cyber lab infrastructure are distinct trust boundaries.
4. **No copied third-party content by default:** external platforms are linked or integrated only through documented official APIs, SSO, embed rights, or explicit content licenses.
5. **Safe-by-default labs:** cybersecurity practice uses fictional or explicitly authorized targets, isolated networks, quotas, reset and teardown, and auditability.
6. **Versioned state:** saves, projects, curriculum, challenge definitions, and API contracts need versioning and migration tests.
7. **Release gates over dates:** do not promote a release based on file count or a green build alone; require its stated manual, automated, security, and learning checks.

## Immediate execution order

1. Keep the V1 manual test pending until the user tests the available Windows build.
2. Complete P1 architecture and Theia/Godot integration feasibility.
3. Implement and test the shared IDE/workspace/language-adapter foundation.
4. Build the real Python worker and workbench (V3).
5. Add further real languages using the same adapter contract (V4).
6. Complete CS and networking foundations, then practical specialties (V5–V6).
7. Continue with world/mobile, accounts/cloud, cybersecurity curriculum, CTFs, labs, provider connectors, and later ecosystem work in the order above.

## Change control

Changes to this map require a short decision record stating the reason, dependencies, impact on existing work, security implications, and acceptance criteria. Reordering is allowed; silently expanding a release is not.
