# Supplied asset inventory

Machine-readable source inventory: `../Build_Reports/asset_inventory.json` and `asset_inventory.csv`. These record the source archive checks and inspected GLB metadata.

## Assets tracked in the current GitHub branch

The clean Git tree contains 6 original ZIP archives:
- `player_character_v1_package.zip`
- `mentors.zip`
- `npcs_3d_v1.zip`
- `worlds_3d_v1.zip`
- `enemies_obstacles_3d_v1.zip`
- `limboai+v1.9.0.demo-project.zip`

The previously generated inventory also records a seventh archive, `limboai+v1.9.0.gdextension-4.8.zip`, with a successful local CRC check. However, that GDExtension ZIP was not present in the reviewed GitHub tree at the time of this audit. The updated `.gitignore` now allows ZIP files directly inside `GAME_DELIVERY/Original_Assets/`; add that local archive to Git if it is still available and needed for reproducibility. V1 does not load LimboAI, so it is not a Windows V1 runtime prerequisite.

## Model counts

| Category | Source models | Preview/duplicate notes |
|---|---:|---|
| Player | 1 unique model | A duplicate standalone copy is preserved |
| Mentors | 10 | Preview model remains in original package |
| NPCs | 40 | Preview model remains in original package |
| Worlds | 10 | Preview model remains in original package |
| Enemies/obstacles | 30 | Preview model remains in original package |
| **Total unique source models** | **91** | Plus 4 preview GLBs and a duplicate player copy in the original inventory |

The project tree contains 92 GLB files because the player model is present twice under separate filenames. The 91 unique source models remain static assets. The original asset archives are preserved and should remain unchanged.

## Technical inspection

The reviewed original GLBs contained no source skins, skeletal animation clips, or morph targets. No FBX/OBJ rigged versions were supplied. Converting a static GLB to another format does not create a rig or animation.

The runtime character system currently creates procedural rigid-part bone attachments based on mesh names. This is a prototype approximation, not weighted skeletal deformation. Facial expression support manipulates named mesh parts; viseme/lip-sync support is unavailable where jaw geometry or facial morph targets do not exist.

The current game project imports the player, ten mentor models, forty NPC models, ten world environments, and thirty enemy/obstacle models. Only a subset of the enemy/obstacle assets is currently used in gameplay.

## Archive and redistribution notes

The earlier local inventory reported CRC success for seven source archives. The current GitHub tree only proves that six archives are committed. Re-run archive CRC checks after restoring any missing local archive to the repository.

Original archive README/license documents are preserved under `../Original_Assets/package_docs`. Available metadata is not sufficient to make a blanket commercial redistribution claim. Review the original creator/source terms before public or commercial release.
