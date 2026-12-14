# Contributing to Code Realm

Code Realm combines game development, education, curriculum design, backend engineering, security, and art production. Clear scope and reviewable work matter more than large unverified changes.

## Before starting
1. Read README.md and PROJECT_RULES.md.
2. Find the relevant blueprint under docs/.
3. Check ROADMAP.md and existing GitHub issues.
4. Propose decisions before implementing changes that affect architecture, curriculum scope, privacy, safety, or monetization.

## Branch and pull-request workflow
- Create a focused branch from current main, such as `feat/python-first-lesson`, `docs/curriculum-prerequisites`, or `fix/progress-sync`.
- Keep each PR focused on one coherent objective.
- Explain the problem, scope, implementation, test evidence, risks, and remaining work.
- Do not merge merely because files exist or a build starts.
- Never force-push shared branches without maintainer approval.

## Commit messages
Use concise conventional prefixes:
- `feat:` new player-facing capability
- `fix:` bug fix
- `docs:` documentation or curriculum
- `test:` tests
- `refactor:` behavior-preserving restructuring
- `build:` tooling or dependency change
- `chore:` maintenance

## Code and content expectations
- Follow the project's formatter, linter, type checker, and engine conventions once configured.
- Add or update tests for behavior changes.
- Never put secrets or real learner data into fixtures, screenshots, logs, or examples.
- Lessons must include outcomes, prerequisites, explanations, practice, expected results, hints, and assessment criteria.
- Cite sources for factual teaching content and record licenses for assets.
- Keep learner-facing Arabic clear and consistent; preserve canonical technical names and code syntax.

## Pull-request checklist
- [ ] Scope is focused and tied to a requirement or issue.
- [ ] Acceptance criteria are met.
- [ ] Tests or manual verification steps are documented.
- [ ] Relevant docs and CHANGELOG.md are updated.
- [ ] No secrets, personal data, or unlicensed content are included.
- [ ] Accessibility, localization, performance, and safety implications were considered.
- [ ] Known gaps are stated explicitly.

Use GitHub issues for bugs, curriculum gaps, and proposals. Do not post private user data or security-sensitive details in public issues.
