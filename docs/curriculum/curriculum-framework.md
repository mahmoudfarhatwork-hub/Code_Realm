# Curriculum Framework

## Curriculum philosophy
Teach transferable problem-solving and software-building ability. The curriculum is a dependency graph, not a flat catalogue of languages. Concepts are introduced when learners have the prerequisites to use them.

## Learning stages
| Stage | Capability | Evidence |
|---|---|---|
| L0 — Orientation | Navigate the learning environment; understand programs and computers | Explain input, output, instructions, and simple sequences |
| L1 — Foundations | Values, variables, conditions, loops, functions, data structures, debugging | Solve small problems independently |
| L2 — Applied programming | Modules, files, errors, tests, and basic persistence | Build a small command-line or interactive tool |
| L3 — Product foundations | Requirements, UI, APIs, databases, Git, and project structure | Build and document a small end-to-end product |
| L4 — Specialization | Frameworks, architecture, testing, deployment, and domain practices | Complete a substantial specialization project |
| L5 — Advanced practice | Performance, security, scalability, observability, and collaboration | Defend design choices and improve a real project |
| L6 — Capstone | Combine disciplines into a maintainable portfolio product | Deliver, test, document, and present a capstone |

Stages describe capability, not age or time spent.

## First path: Python
Python is the first language because it introduces programming concepts with relatively little syntax overhead and supports many later specializations.

Suggested concept sequence:
1. What programs do; editor, execution, and output.
2. Values, variables, types, and expressions.
3. Input/output and strings.
4. Conditions and boolean logic.
5. Loops and iteration.
6. Functions, parameters, return values, and scope.
7. Lists, dictionaries, tuples, and sets.
8. Errors, exceptions, and debugging.
9. Files and structured data.
10. Modules, packages, and environments.
11. Testing, decomposition, and readable code.
12. Small projects combining the concepts.

Validate exact sequence, examples, and difficulty with learner testing before release.

## Language portfolio
Potential paths include Python; JavaScript and TypeScript; HTML and CSS; SQL; Java and C#; C and C++; Go and Rust; PHP and Dart; shell scripting and PowerShell.

This is a scope map, not a promise that all languages ship at once. Each path needs a purpose, prerequisites, target projects, runtime strategy, and maintenance owner.

## Specialization format
Each path contains core concepts, prerequisite checks, guided exercises, debugging tasks, progressively realistic projects, tests, documentation, accessibility/security practices, and a capstone with a transparent rubric.

## Lesson specification
Every lesson defines:
- Stable ID and version.
- Observable learning outcomes and prerequisites.
- Explanation and worked example.
- Practice task and expected behavior.
- Tests or assessment rubric.
- Graduated hints and common-error feedback.
- Accessibility and Arabic localization notes.
- Estimated effort as guidance, not a deadline.
- Author, reviewer, sources, and revision history.

## Assessment and mastery
Use multiple forms of evidence: predict and explain output, write or modify a solution, debug a new failure, pass behavioral tests, explain trade-offs, transfer the concept, and build an integrated project.

AI feedback may explain errors, but objective requirements should use deterministic tests and reviewed rubrics. Do not grade solely by matching one exact code string.

## Content quality gates
A lesson is publishable only after subject review, code/test validation, Arabic language review, accessibility review, and age-appropriateness review.
