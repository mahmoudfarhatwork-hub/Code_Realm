# Supplied asset inventory

The machine-readable source of truth is `../Build_Reports/asset_inventory.json` and `asset_inventory.csv`. They record all seven archive CRC checks, sizes, SHA-256, all 96 inspected GLB entries (including duplicates/previews), format, local accessor-bound estimates, mesh/material counts, skins, animations, morph targets, and triangle estimates.

| Package | Usable source content | Inspection result |
|---|---:|---|
| `player_character_v1_package.zip` | player model and package docs | GLB 2.0; static; 0 skins, animations, and morph targets |
| `player_character_v1.glb` | separate player copy | Same original model bytes as package copy; preserved separately |
| `mentors.zip` | 10 mentor models | Static GLBs; no source skeletons or animation clips |
| `npcs_3d_v1.zip` | 40 NPC models | Static GLBs; no source skeletons or animation clips |
| `worlds_3d_v1.zip` | 10 realm environments and preview | GLB environments are used in the project; preview retained in original package |
| `enemies_obstacles_3d_v1.zip` | 30 enemies/obstacles and previews | Static GLBs; retained as originals; no supplied rig or animation data |
| `limboai+v1.9.0.demo-project.zip` | demo source, docs, scripts, assets | Archive CRC passes; demo files are retained in originals and not copied wholesale into the game |
| `limboai+v1.9.0.gdextension-4.8.zip` | LimboAI native extension, libraries, icons/docs | Archive CRC passes; Godot runtime load check currently fails with `Unavailable` |

All seven archives pass Python `zipfile.testzip()` CRC verification. The 96 manifest rows contain 91 unique source model GLBs plus the separate duplicate player copy and four preview GLBs; source model categories are 1 player, 10 mentors, 40 NPCs, 10 worlds, and 30 enemies/obstacles. The project model folders contain 92 GLBs because the player is preserved both as package and standalone source copy. Four preview models remain inside the untouched source ZIPs rather than as project assets.

No FBX or OBJ was supplied or generated. Converting these GLBs would not create rigs or animation data, so conversion was not presented as a preparation step. Dimensions are approximate bounds from local glTF POSITION accessor metadata and do not apply node transforms.

## License note

Original archive README/license files are preserved in `../Original_Assets/package_docs`. The available metadata does not establish redistribution rights for every model; check the original creator/source terms before public release.
