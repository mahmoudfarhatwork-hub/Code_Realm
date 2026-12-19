# Code Realm — Art Direction

## Identity

The game uses a fantasy-tech academy visual language: ancient stone structures, crystalline portals, floating knowledge motifs, and clean modern interface panels. The mood is adventurous and welcoming rather than dark horror.

## Brand assets

- assets/branding/code_realm_logo.svg — original emblem: portal frame, knowledge crystal, and open book.
- assets/backgrounds/academy_home.svg — original title-screen environment artwork.

The logo is intentionally symbol-first. All brand wording is rendered by the game UI so Arabic and English names remain crisp and correctly directed.

## Palette

| Token | Dark mode | Light mode |
|---|---|---|
| Background | #081326 | #edf3fb |
| Surface | #101f37 | #ffffff |
| Primary accent | #16b9d5 | #087eae |
| Secondary gold | #f5bd55 | #a86b05 |
| Main text | #edf5ff | #14243a |

## Screen rules

- Keep the same panel, corner-radius, spacing, and button styles across title, settings, pause, lesson, and result screens.
- Use dark mode by default; expose light mode in Settings.
- Arabic prose uses RTL layout; code editor contents remain LTR.
- Use gold only for reward/achievement emphasis and cyan for primary interaction.
- Avoid text baked into generated artwork. UI copy comes from localization resources.

## World rules

- The first zone is the Code Academy courtyard.
- Portal and academy architecture use navy stone, cyan crystal light, and restrained gold trim.
- Keep decorative geometry low-cost and compatible with the Compatibility renderer.
- Add named spawn markers and interactable characters through scene contracts, not hard-coded world coordinates in player logic.
