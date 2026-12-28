# Code Realm — Asset Collection and Visual QA Roadmap

**Baseline:** 2026-12-28  
**Target branch:** `assets/visual-qa-and-rigging`  
**Engine:** Godot 4.8

## Verified inventory

| Area | Existing state |
|---|---|
| Core models | 1 player, 10 mentors, 40 NPCs, 10 realm models, 12 enemies, 10 traversal obstacles, 8 hazard/puzzle props |
| Third-party models | 222 Quaternius models already imported (13 earlier + 209 expanded CC0 batch) |
| Audio | 6 WAV files: collect, error, jump, success, travel, world theme |
| Branding/UI | Main logo and background artwork exist |
| Lessons | 3 bilingual Python Foundations exercises |
| Main art gap | Weighted humanoid skinning, reusable animation clips, and visual review |
| Main environment gap | Ten realm source models are not ten independently authored playable worlds; game still uses a shared hub-style space |

The immediate shortage is not generic props. It is high-quality rigged/animated characters and deliberate realm assembly.

## Sources to use

### P0 — character and animation candidate

**Kenney — Animated Characters Retro**
- Creator page: https://kenney.nl/assets/animated-characters-retro
- Creator listing/download mirror: https://opengameart.org/content/animated-characters-3
- Download: https://opengameart.org/sites/default/files/kenney_animated-characters-retro.zip
- The creator page identifies CC0. The creator listing names Kenney as author and CC0 as the license, with five skins, four body types, and ten animations in FBX/GLB formats.
- This is a candidate only. It must pass Godot rig/animation import and model-assisted visual comparison before replacing or supplementing the current player.

### P1/P2 — only when a measured gap remains

| Need | Source | License note |
|---|---|---|
| More humanoid motion | https://quaternius.com/packs/universalanimationlibrary2 | Pack page identifies CC0 and 130+ animations; verify the actual free-download subset and retargeting first |
| Additional base characters | https://quaternius.com/packs/universalbasecharacters | CC0 page; free edition is a subset, do not assume source files are free |
| PBR materials / HDRI | https://polyhaven.com/ | Provider states all assets are CC0 |
| More PBR materials / HDRI | https://ambientcg.com/ | Provider states all assets are CC0 |
| Optional UI sounds | https://kenney.nl/assets/interface-sounds | Kenney CC0; not needed unless a real V1 gap is found |

## Ordered roadmap and weighted completion

Percentages apply to the asset acquisition/integration program, not overall game completion. A step completes only when its acceptance evidence exists.

| Step | Goal | Deliverable / exit criteria | Weight | Current |
|---:|---|---|---:|---:|
| 1 | Inventory and licensing baseline | Existing asset audit, duplicates identified, engine and format baseline | 10% | 100% |
| 2 | Acquire rigged character candidate | Original ZIP, CC0 evidence, archive SHA-256, per-file manifest | 15% | 65% |
| 3 | Validate rig and animation | Godot imports all GLB/glTF scenes; detects meshes, Skeleton3D and animation clips | 15% | 0% |
| 4 | Compare candidate visually | Actual game captures and model-assisted comparison with existing player | 10% | 0% |
| 5 | Integrate accepted character | Retarget idle/walk/run/jump/interact; scale/collision tests; no replacement before acceptance | 15% | 0% |
| 6 | Build one complete realm | Modular layout, terrain, unique props, collision, lighting, navigation and performance checks | 15% | 10% |
| 7 | Fill the other nine realms | Unique visual identity and documented sources for each realm | 10% | 0% |
| 8 | Visual and performance QA | Reproducible captures, vision review, frame-time, draw calls, memory and scene-load measurements | 10% | 50% |

## Visual QA: how the model will review the game

1. GitHub Actions runs the actual Godot 4.8 project under Xvfb and software OpenGL.
2. The capture harness renders three real states: main menu, in-game HUD/world, and Python Lab.
3. CI rejects missing, malformed, tiny, blank/flat, or duplicate screenshots.
4. Screenshots and logs are uploaded as a 14-day Actions artifact.
5. The artifact is then downloaded into the ChatGPT conversation and inspected by a vision-capable model. This vision review is separate from mechanical CI success.
6. Review findings become fixes; the workflow is rerun and before/after images are compared.

GitHub Actions in this repository does not itself invoke a hosted vision model. No API key or paid model service is assumed. The workflow supplies real images for model-assisted review.

## Current weighted completion: 26.25% (rounded to 26%)

Calculation: Step 1 (10.00) + Step 2 (9.75) + Step 6 (1.50) + Step 8 (5.00) = 26.25 percentage points. Step 2 counts source verification and the importer/workflow implementation, but not a completed download. Step 8 counts the capture harness and CI wiring, but not a successful run or model inspection. These are implementation-progress estimates, not a claim that the new pack has already been imported or visually approved.

## Progress rules

- Only verified evidence advances a step.
- Downloaded files do not count as integrated assets.
- Headless imports do not count as visual approval.
- A visually accepted candidate does not automatically replace the current player.
- Asset commits stay on `assets/visual-qa-and-rigging`; `main` is not changed and merge remains a separate review decision.
