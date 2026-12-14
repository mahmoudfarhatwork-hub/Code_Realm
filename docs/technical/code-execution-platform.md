# Code Execution Platform

## Purpose
Learners need to run and test code. Submitted code is untrusted and must be treated as potentially harmful, even when an exercise is benign.

## Non-negotiable boundary
Never execute learner code inside the Godot client, trusted backend API process, CI runner with secrets, or a shared environment containing other learners' data.

## Logical components
1. **Submission API:** authenticates the player, validates lesson permissions, and enforces input-size and request quotas.
2. **Job queue:** creates a short-lived job with a unique ID, runtime profile, test bundle version, and resource policy.
3. **Scheduler:** assigns work only to an eligible isolated worker pool.
4. **Ephemeral worker:** executes one bounded task and is destroyed or reset before reuse.
5. **Result normalizer:** returns structured output, exit status, test outcomes, and safe error categories.
6. **Cleanup and audit:** removes temporary data and retains only justified metadata under a defined retention policy.

## Isolation requirements
- Use operating-system or virtualization isolation appropriate to the threat model.
- Apply strict CPU, memory, process, disk, output, and wall-clock limits.
- Restrict network access by default; exceptions must be explicit and reviewed.
- Mount only minimum read-only test inputs and a bounded temporary workspace.
- Do not mount host paths, container sockets, secrets, service credentials, or other learners' files.
- Run with least privilege and prevent privilege escalation through platform controls.
- Separate runtime images by language/version; keep them patched and reproducibly built.
- Enforce output truncation and cleanup after success, timeout, crash, or cancellation.

## Assessment model
- Prefer deterministic tests and explicit rubrics.
- Keep hidden tests separate from learner-readable solution material.
- Validate submissions against the lesson's declared runtime and input/output contract.
- Avoid exact source-string matching where behavior is what matters.
- AI feedback can explain results but cannot override objective tests without a reviewable policy.

## Abuse and cost controls
Use per-account/IP/global quotas as appropriate; request-size, queue-depth, and concurrency ceilings; timeouts and cancellation; backpressure; monitoring; budget alerts; and an emergency disable switch.

## Privacy
Do not place secrets or personal data in execution environments. Do not retain source code/output longer than needed unless the learner explicitly saves a portfolio artifact under clear terms.

## Validation gates
Before public use, commission a security review of isolation and test resource exhaustion, tenant separation, cleanup, and recovery. Passing ordinary unit tests is not evidence that a sandbox is secure.
