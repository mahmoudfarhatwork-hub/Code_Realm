# Project Rules

These rules govern Code Realm until replaced by an approved decision.

## Product truth
- Treat the product as a long-term educational RPG vision implemented in verified phases.
- Never describe planned systems as implemented, tested, secure, or production-ready.
- The intended outcome is real project-building ability in chosen specializations, not expert-level mastery of every language or a guaranteed job.
- Keep Arabic-first learning and Godot as the current engine direction unless an approved decision changes them.

## Engineering
- Prefer modular, readable, typed code and small reviewable changes.
- Pin engine, SDK, package, and tool versions when executable projects are introduced. Never invent version numbers.
- Document each dependency's purpose, license, maintenance status, and alternatives.
- Separate game presentation, curriculum content, backend services, and untrusted code execution.
- Never run learner code in the game client, trusted API process, CI runner with secrets, or a shared trusted worker.
- Use deterministic acceptance tests for grading wherever practical. AI feedback may assist but must not be the sole authority for high-stakes progression.
- Preserve save compatibility or provide explicit migrations.

## Security and privacy
- Never commit passwords, API keys, tokens, certificates, private learner data, or production configuration.
- Use safe example configuration without real secrets.
- Collect the minimum personal data necessary and document purpose, retention, access, and disclosure.
- Design age-appropriate protections, moderation, reporting, and parental controls before enabling social features or payments for younger users.
- Treat player input, uploads, generated artifacts, and code as untrusted.

## Learning and content
- Every lesson needs prerequisites, measurable outcomes, explanation, examples, practice, feedback, assessment, and accessibility/localization notes.
- Provide graduated hints; copying completed solutions must not be the default.
- Use original examples and properly licensed assets; record source and license.
- Mastery requires independent evidence, not merely opening a lesson or earning XP.

## Repository hygiene
- Keep documentation links valid and update the index when adding major documents.
- Exclude engine caches, local builds, logs, secrets, and temporary exports from Git.
- Use descriptive conventional commit messages and feature branches with pull requests.
- Never rewrite shared history or force-push without explicit approval.
- Update CHANGELOG.md for meaningful changes.

## Definition of done
1. Scope and acceptance criteria are clear.
2. Relevant tests/reviews were completed and results recorded.
3. Documentation and migrations are updated where needed.
4. No secrets or unlicensed assets were introduced.
5. Known limitations and follow-up work are stated honestly.
