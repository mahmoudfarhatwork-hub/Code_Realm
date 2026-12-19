# V1 Starter Curriculum

## Learning path

The Code Academy starter path is a short, sequential introduction. The mentor offers the next available challenge; lesson prerequisites are enforced by the catalog and lesson manager.

| Order | Lesson | Exercise contract | Prerequisite | Reward |
|---|---|---|---|---:|
| 1 | Hello, World! | One literal string inside print() | None | 50 XP |
| 2 | The Variable Box | Assign a string to one identifier, then print that identifier | lesson_01 | 50 XP |
| 3 | The Arithmetic Gate | Print the sum of two positive integers | lesson_02 | 50 XP |

## Assessment rules

- Each exercise has one expected output stored in its versioned JSON lesson file.
- The Arabic and English prompt, starter code, hint, and expected output are stored separately. Changing the UI language changes the exercise answer contract as well.
- The validator parses only the stated exercise grammar. It does not invoke Python, a shell, eval, or an operating-system process.
- The lesson catalog rejects unknown exercise types, unsupported schema versions, duplicate IDs, invalid prerequisites, and incomplete Arabic/English translations.
- A lesson can be completed only once.
- The XP reward is persisted before the success result is presented. When persistence fails, the reward and completion are rolled back.
- Code examples remain left-to-right in both locales.

## Extension rules

New lesson types require all of the following before content is added: an explicit input grammar, success and failure cases, deterministic validator tests, localized prompt/hint/starter-code/expected-output fields, prerequisite decision, and a matching JSON fixture. Arbitrary code execution is outside V1 scope.
