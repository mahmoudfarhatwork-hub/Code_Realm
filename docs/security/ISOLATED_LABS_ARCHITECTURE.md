# Isolated Training Labs and CTF Architecture

- **Status:** Future target design; no cyber lab infrastructure is deployed.
- **Date:** 2026-12-19
- **Related:** [Platform architecture](../architecture/PLATFORM_ARCHITECTURE.md), [release map](../roadmap/RELEASE_MAP_V1_V50.md).

## 1. Objective

Code Realm may later provide practical computer-science, networking, and cybersecurity learning through CTF challenges, simulated websites, mock services, virtual networks, and role-based training environments.

The goal is to teach concepts and professional workflows in environments Code Realm owns or is explicitly authorized to use. These labs are not a bridge to test arbitrary public websites, networks, or devices.

## 2. Separate lab control plane from lab workloads

### Lab control plane

Responsible for:
- authenticating the learner and checking entitlement;
- selecting an approved lab template and version;
- allocating an isolated lab instance;
- assigning bounded CPU, memory, disk, and runtime;
- issuing short-lived lab access credentials;
- recording lifecycle and audit events;
- enforcing expiration, stop, reset, and cleanup;
- returning structured lab status to the game.

### Lab workload plane

Contains only the temporary training target and its generated data. It must not contain production secrets or have access to the platform's account database, other learner sessions, or unrelated workloads.

A lab instance is disposable. Reset restores a known snapshot; teardown removes its resources and temporary credentials.

## 3. Isolation requirements

- Use a dedicated VM, container, or stronger isolation boundary appropriate to the workload and threat model.
- Separate lab networks from the host, production services, and other learners.
- Deny outbound internet access by default. Any exception must be explicit, time-bounded, restricted to approved destinations, and reviewed.
- Do not mount the host home directory, personal documents, browser profiles, SSH keys, or cloud credentials into a lab.
- Never place production API keys, Supabase service-role secrets, CI secrets, or provider tokens in a learner workspace.
- Enforce memory, CPU, disk, process, time, and concurrency limits.
- Apply per-session identity and authorization; a learner must never be able to address another learner's lab.
- Record required security events without collecting unnecessary personal data or private source code.
- Destroy the environment and revoke its temporary access when it expires or is stopped.

A container alone is not automatically a sufficient security boundary for every exercise. The isolation choice must be justified per lab class.

## 4. Training environment catalogue

| Environment type | Educational purpose | Data/targets |
|---|---|---|
| Web application simulator | Understand secure web design and assessment concepts | Fictional sites, mock APIs, synthetic accounts and databases |
| Network simulator | Learn addressing, routing, services, segmentation, and troubleshooting | Virtual topology and non-routable training networks |
| Linux/Windows administration | Learn users, permissions, logs, services, and configuration | Disposable virtual machines with synthetic data |
| Blue Team / SOC | Alert triage, log reasoning, detection concepts, and incident workflow | Generated logs and synthetic alerts |
| Digital forensics | Evidence handling, timelines, artifact interpretation, and reporting | Curated synthetic evidence sets |
| Cloud and container simulator | Identity, configuration, deployment, and security principles | Mock cloud resources and isolated container workloads |
| Red Team / assessment practice | Learn authorized assessment methodology in a controlled environment | Explicitly scoped, Code Realm-owned training targets only |
| Purple Team exercises | Connect controlled validation with detection and response | Shared scenario snapshots and generated telemetry |

For malware-analysis education, prefer synthetic artifacts and static, non-executing analysis. Do not execute live malicious code on a learner's machine.

## 5. CTF engine model

A challenge should be an immutable, versioned content package with:
- challenge ID and version;
- title, category, difficulty, objectives, and prerequisites;
- setup instructions and safe-lab requirements;
- hints with controlled release policy;
- expected evidence and server-side validation rules;
- scoring metadata and maximum attempts/rate limits;
- reset and expiration behavior;
- author, reviewer, publication status, and license/provenance.

The client may display challenge content and submit an answer. It must not be trusted to award points or assert a successful result. The server validates submissions, applies rate limits, prevents replay/double-awards, and stores only the attempt data needed for progression and audit.

## 6. External training-platform connectors

Potential future providers include TryHackMe, Hack The Box, CyberTalents, and other education or competition platforms.

Each connector must begin with a provider capability review:
1. official API and authentication availability;
2. documented SSO, link-out, embed, or classroom support;
3. permitted progress/result exchange;
4. content display, redistribution, and licensing rights;
5. rate limits, user consent, data retention, and deletion obligations;
6. operational ownership, outages, version changes, and support.

If a provider does not explicitly permit a capability, Code Realm must not scrape content, copy rooms/challenges, proxy private pages, or mirror proprietary course material. Use a normal external link or a manually curated provider listing that is permitted by the provider's terms.

External provider credentials and tokens belong in a server-side connector vault or approved secret store, never inside Godot or a lab.

## 7. Safety and abuse controls

- Labs are private to the learner or explicitly assigned cohort.
- Social access, team collaboration, and public leaderboards require separate privacy and moderation reviews.
- All practical targets have an explicit owner, scope, expiration, and reset path.
- No challenge or task should require attacking an unrelated real system.
- The lab launcher must present the allowed scope and the stop/reset controls before start.
- A lab must stop automatically when its lease expires or resource budget is exceeded.
- Lab templates and generated datasets require security and curriculum review before publication.

## 8. Acceptance tests before any public lab release

- [ ] A learner cannot access another learner's workspace or lab.
- [ ] Lab network cannot reach the host, production systems, or unrelated public destinations.
- [ ] No production secret or host credential is present in the lab.
- [ ] Resource exhaustion is contained and the lab is terminated.
- [ ] Reset returns the environment to a known baseline.
- [ ] Stop, expiry, crash, and cleanup paths revoke access and remove resources.
- [ ] CTF result verification is server-side and resistant to replay.
- [ ] Audit logs record lifecycle and security events without unnecessary sensitive data.
- [ ] Provider integrations comply with documented API and content rights.
- [ ] Privacy, moderation, and incident-response procedures are ready for the target audience.

## 9. Delivery order

1. Teach computer-science and networking foundations.
2. Add security fundamentals and secure-development lessons.
3. Deliver CTF challenge definitions and server-side scoring.
4. Add synthetic Blue Team, SOC, and forensics scenarios.
5. Add fictional web/network/system labs with isolation and reset.
6. Add authorized assessment simulations only after the lab boundary is verified.
7. Add external platform connectors only after provider permissions are confirmed.
