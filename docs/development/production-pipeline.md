# Production Pipeline

## Work breakdown
Organize production into small vertical slices connecting design, curriculum, engineering, art, QA, and release.

Each work item should define the problem, target learner, product/learning outcomes, dependencies, non-goals, acceptance criteria, design/technical notes, privacy/security/accessibility/localization implications, tests, and reviewer.

## Content lifecycle
1. Draft lesson or quest.
2. Technical and subject-matter review.
3. Learning-design review.
4. Arabic localization and terminology review.
5. Accessibility and age-appropriateness review.
6. Automated schema/content validation.
7. Playtest and learner feedback.
8. Publish an immutable content version.
9. Monitor quality and revise through a new version.

## Asset lifecycle
For each asset, record source, author, license, attribution, modification history, format, and intended use. Reject unclear rights. Optimize textures, meshes, audio, and animation for supported hardware.

## Godot project organization
The eventual game project should separate reusable systems, feature scenes, UI, resources, content data, tests, and generated artifacts. Final folder conventions should be set with the first executable project and then kept consistent.

## Decision records
Use ADRs for costly-to-reverse decisions: engine/version, renderer, backend, identity, storage, code execution, multiplayer, and payments.

Each ADR records context, constraints, options, decision, consequences, security/privacy effects, cost, and reconsideration conditions.

## Release process
Use versioned builds and content releases; separate development, staging, and production configuration; automate reproducible builds and tests; require approval for production migrations/releases; maintain rollback and incident procedures; and review size, rights, and included data before publishing assets/builds.

## Budget discipline
Start with free/open-source tooling where suitable. Track expected costs before enabling hosted databases, code execution, storage, analytics, multiplayer, or payment services. Never assume free tiers are unlimited or production-suitable.
