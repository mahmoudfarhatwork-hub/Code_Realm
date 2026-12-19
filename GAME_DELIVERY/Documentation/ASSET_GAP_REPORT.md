# Code Realm asset gap report

## Verified assets already in the repository

The committed source inventory records **91 unique 3D source models**:

| Category | Existing count |
|---|---:|
| Player | 1 |
| Mentors | 10 |
| NPCs | 40 |
| World environments | 10 |
| Enemies | 12 |
| Traversal obstacles | 10 |
| Hazard and puzzle props | 8 |
| **Total** | **91** |

The Godot project tree contains 92 GLB files because the player model has a duplicate standalone copy. It is still 91 unique source models.

The project also contains 6 WAV audio files: collect, error, jump, success, travel, and world_theme. No new music or sound-effects download is required for the V1 pipeline.

Six original source ZIP archives are tracked in the repository. The LimboAI v1.9.0 Windows runtime package is downloaded and SHA-256 verified automatically by the Windows pipeline.

## The actual gap

The asset audit found that the supplied 91 GLB models have no source skin weights, skeletal rigs, animation clips, or facial morph targets. The runtime currently attaches separate mesh parts to generated bones, which is a prototype animation approximation.

This is an animation/rigging gap, not a missing-model-count gap. The ten worlds, ten mentors, forty NPCs, player, and enemy/obstacle source models are already present.

## One recommended download

**Download count: 1 asset pack. Use only the models that fit the game; do not import all 52 models automatically.**

- Pack: Quaternius — Ultimate Animated Character Pack.
- Available content: 52 model entries; the creator describes 50+ animated characters with multiple animations.
- Formats: FBX, OBJ, and Blend.
- License: CC0, as listed by the pack.
- Intended use: select one player candidate, one mentor/NPC candidate, and one enemy candidate if the art style fits; reuse the pack's humanoid animation data where compatible.
- Official pack page and download entry: https://quaternius.com/packs/ultimatedanimatedcharacter

Preview the character style before choosing a replacement for the custom sci-fi player. The custom player GLB should not be replaced without a visual comparison and an explicit acceptance decision.

## Do not download these again

- 10 world models: already present.
- 10 mentor models: already present.
- 40 NPC models: already present.
- 12 enemy models: already present.
- 10 obstacle models and 8 hazard/puzzle props: already present.
- Audio/music pack: not needed for V1; six WAV files are already committed.

## Not a V1 download requirement

Facial blendshapes/visemes and fully weighted production rigs for every NPC are polish/expansion work. The V1 vertical slice only needs a stable player, one working mentor interaction, a functional lesson loop, and a tested Windows release. The remaining static models can stay in the project for later realm expansion.

## Where to place the downloaded pack

Keep the original ZIP unchanged and place it under:

GAME_DELIVERY/Original_Assets/animated_characters_pack.zip

Do not delete or overwrite the existing original asset archives. Once the pack is supplied, the project can inspect its included characters, rigs, animation names, file formats, and license notes before choosing any models for integration.
