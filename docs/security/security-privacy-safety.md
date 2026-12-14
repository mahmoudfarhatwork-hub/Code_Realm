# Security, Privacy, and Player Safety

## Security principles
- Least privilege, defense in depth, secure defaults, and explicit trust boundaries.
- Treat client requests, uploads, generated artifacts, and code as untrusted.
- Keep credentials out of the repository and client.
- Validate authorization on the server for every protected action.
- Use supported cryptographic libraries and managed secret storage, not custom cryptography.
- Maintain dependencies and respond to disclosed vulnerabilities.

## Data minimization
For every data field, document purpose, lawful basis where applicable, visibility, retention, deletion path, and authorized roles. Avoid collecting information simply because it might be useful later.

Separate identity, learning progress, billing references, moderation reports, and operational logs according to access needs. Do not put private details into analytics events.

## Learner code and files
- Treat all submissions as untrusted and use the isolated execution design.
- Validate uploads according to type and purpose.
- Restrict file size and storage quotas.
- Never expose one learner's files, execution output, or progress to another learner without clear consent and access rules.

## Age-appropriate safety
The audience may include minors. Before accounts, community features, or payments launch, review applicable child privacy and consumer protection requirements in target markets.

Design for age-appropriate defaults, clear privacy settings, parental consent/controls where required, minimal public profile data, no unsolicited direct messages by default, easy reporting/blocking, human-reviewed escalation for serious reports, moderation of names/text/uploads, and a clear support path.

Avoid manipulative streaks, urgency prompts, or purchase pressure.

## Abuse prevention
Rate-limit sensitive endpoints, protect account recovery, monitor suspicious automation, and define incident response. Do not rely on client-side checks for entitlements or moderation.

## Privacy operations
Create public privacy notices and retention schedules before launch. Establish procedures for access, correction, deletion, consent withdrawal, and required records. Review third-party processors and data transfer locations.

## Threat-model checklist
For each major feature, identify assets, actors, trust boundaries, abuse cases, mitigations, logs, residual risks, and verification tests. Revisit when adding uploads, code execution, public sharing, chat, multiplayer, payments, or analytics.

## Release gate
No feature handling personal data, payments, social content, or untrusted code is production-ready until privacy, security, abuse, and recovery reviews are documented.
