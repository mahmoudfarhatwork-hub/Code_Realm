# Code Realm

**Learn to Code. Build Your World.**

Code Realm is an Arabic-first, online 3D learning RPG designed to take players from zero programming knowledge to the ability to design, build, test, and present real software projects.

> **Project status:** Early playable foundation, still in active development. The `GAME_DELIVERY/Game_Project` folder now contains a Godot 4.8 vertical slice with 10 connected realm scenes, a player controller, lesson tile challenges, progression/save data, navigation, physics props, generated sound effects, UI, and runtime-derived humanoid animation systems. This is not a complete game or production-ready release; see `GAME_DELIVERY/Documentation/STATUS.md` for verified coverage and remaining work.

The development branch is `development/full-game`. The original downloaded archives are preserved in `GAME_DELIVERY/Original_Assets`; model source files remain static. Runtime rigs and animation clips are generated separately and do not modify the source GLBs.

## Product at a glance

| Area | Direction |
|---|---|
| Genre | Educational RPG, adventure, exploration, puzzles |
| World | Large, explorable 3D world built progressively |
| Visual direction | High-quality stylized / cartoon 3D |
| Learning language | Arabic-first explanations and UI; programming syntax and technical identifiers remain in their original form |
| First programming language | Python |
| Engine | Godot |
| Connectivity | Online-first product vision |
| Business model | Free core experience with optional subscription |
| Audience | Broad audience; learning paths and safety controls must account for different ages |
| Initial development constraint | Zero-budget start; prefer free/open-source tooling and defer paid infrastructure until justified |

## What players should be able to build

Learning is organized around outcomes, not memorizing syntax. Across the full curriculum, players work toward building:

- Websites, frontends, backends, APIs, and full-stack applications.
- Mobile applications for Android and iOS.
- Desktop applications, command-line tools, and developer utilities.
- Databases, integrations, bots, scripts, and automation.
- 2D and 3D games and game-development tools.
- Data-processing, analytics, and introductory AI/ML projects.
- Linux, networking, deployment, cloud, and DevOps workflows.
- Tested, documented, maintainable software projects suitable for a public portfolio.

Finishing the game is not a job guarantee and cannot make someone an expert in every technology. The intended outcome is a strong shared foundation, demonstrable project experience, and deep competence in one or more chosen specializations.

## The ten learning realms

1. **Foundations & Logic** — computational thinking, algorithms, problem solving, and core programming concepts.
2. **Programming Languages** — Python first, followed by carefully sequenced language paths.
3. **Web Kingdom** — HTML, CSS, JavaScript/TypeScript, frontend, backend, APIs, and full-stack products.
4. **Mobile City** — mobile development, app architecture, device capabilities, and deployment.
5. **Desktop Empire** — desktop applications, CLI tools, operating-system integration, and developer utilities.
6. **Automation Frontier** — scripts, bots, workflows, and service integrations.
7. **Gamecraft Realms** — 2D/3D gameplay, game architecture, physics, tools, and production.
8. **Data & AI Lands** — SQL, data engineering, analytics, machine learning, and responsible AI.
9. **Systems & Infrastructure** — Linux, networking, cloud concepts, containers, CI/CD, and operations.
10. **Software Engineering Citadel** — architecture, testing, security, performance, collaboration, and maintainability.

Each realm is intended to contain regions, missions, challenges, projects, mastery checks, and optional advanced branches. The curriculum must be authored and reviewed as a coherent dependency graph before large-scale content production.

## Core design principles

- **Build real things:** every major learning segment should lead to a working artifact or explainable skill.
- **Teach understanding:** explain why a solution works, not only what to type.
- **Progressive challenge:** use hints, feedback, debugging, and mastery checks instead of answer-copying.
- **Accessible Arabic-first learning:** clear Arabic instruction, with original English technical terms introduced consistently.
- **Honest mastery:** distinguish exposure, practice, independent implementation, and verified mastery.
- **Safe by design:** untrusted learner code must run in isolated execution environments, never inside the trusted game or API process.
- **Online with resilience:** account and progress services should be designed for secure synchronization and graceful handling of disconnections.
- **Evidence over claims:** features are complete only after documented tests and acceptance checks pass.

## Repository map

```text
.
├── README.md
├── PROJECT_RULES.md
├── CONTRIBUTING.md
├── ROADMAP.md
├── CHANGELOG.md
├── .gitignore
├── .gitattributes
└── docs/
    ├── vision/
    ├── game-design/
    ├── curriculum/
    ├── specializations/
    ├── world-design/
    ├── technical/
    ├── security/
    ├── ui-ux/
    ├── monetization/
    ├── testing/
    └── development/
```

See [the roadmap](ROADMAP.md) for the proposed delivery sequence and [the documentation index](docs/README.md) for the blueprint.

## Development approach

The product vision describes the intended complete game. Implementation is phased so the project can start without a development budget:

1. Validate the product, curriculum, and technical assumptions.
2. Build a small, testable Godot vertical slice around one complete Python learning loop.
3. Add content and systems behind stable interfaces.
4. Introduce online services and isolated code execution only with security, cost, and operational controls.
5. Expand the realms using reusable content pipelines and measurable learning outcomes.

The initial milestone is **not** a full open world. It is a verified learning experience that proves the teaching loop, game feel, accessibility, and technical foundation.

## Current technology direction

- **Game engine:** Godot. The exact engine version and renderer are to be pinned when the project build is created.
- **Game scripting:** GDScript for engine-side logic; other languages are taught inside the learning experience as curriculum content.
- **Backend:** provider-agnostic service architecture; choose concrete hosting and database providers only after evaluating cost, security, and operational needs.
- **Data:** relational storage for account and progression records; object storage for appropriate user-generated artifacts and content.
- **Code evaluation:** isolated, ephemeral execution workers with strict resource, filesystem, network, and time limits.
- **Quality:** automated tests plus manual gameplay, accessibility, security, and learning-outcome reviews.

No credentials, API keys, private learner data, or production secrets belong in this repository.

## Getting involved

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [PROJECT_RULES.md](PROJECT_RULES.md) before making changes. Product decisions that affect architecture, curriculum scope, safety, or monetization should be recorded in an Architecture Decision Record (ADR) or the relevant blueprint document.

## Current limitations

- No playable Godot project has been added yet.
- No backend, database, authentication, payment, or code-runner service has been implemented.
- No curriculum is yet approved lesson-by-lesson; the curriculum document is a framework and scope map.
- No art assets, music, fonts, or other third-party assets are included.
- No service is claimed to be production-ready until implemented, tested, and reviewed.

---

**Status:** Blueprint initialized.  
**Repository:** [mahmoudfarhatwork-hub/Code_Realm](https://github.com/mahmoudfarhatwork-hub/Code_Realm)
