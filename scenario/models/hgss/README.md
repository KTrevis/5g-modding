# HeartGold 3D models

Source: the Japanese HeartGold archive supplied for this project. The export covers the supplied game only. No SoulSilver ROM was used.

[models.tsv](models.tsv) maps 2,226 source references to 1,641 distinct NSBMD files in [heartgold-jp.zip](heartgold-jp.zip). Search by internal name or by archive and member number. Identical files share one ZIP entry. The ZIP also contains the original separate Nitro textures and animations. Its index.json records the source, member and byte offset for each resource. A member can contain several resources.

| Folder | Source | Contents |
| --- | --- | --- |
| field | a/0/4/0 | Exterior buildings and props |
| room | a/1/4/8 | Interior props |
| land | a/0/6/5 | Map geometry |
| a, data | Other archives and files | Other models, animations and textures |

Models with an embedded TEX0 block carry their own textures. Separate texture sets and animations remain in their source groups. This archive is a reference library. Kenon only loads the seven files in [field](field) registered in the map compiler.

## Viridian City

HeartGold land member 118 places the four facades and seven streetlights. The Kenon plan uses 0xC000 plus the field member number. The compiler extracts the textures into the shared building pack and assigns local IDs to the models and doors.

| Member | Kenon ID | Role | Adaptation in the working copy |
| --- | --- | --- | --- |
| 315 | 49467 | East house | Facade with door 94 |
| 316 | 49468 | North house | Windows moved apart for a central door 94 |
| 317 | 49469 | Trainers’ School | 62.5% scale, rear flowers moved 64 source units toward the building |
| 318 | 49470 | Gym | 150% scale with door 16 |
| 329 | 49481 | Streetlight | Original model, placed three tiles above ground to match its high origin |
| 94 | 49246 | House door | Shared by both houses |
| 16 | 49168 | Gym door | 150% scale |

The seven streetlights follow the current street layout. Two pairs flank the west road. Three lights line the east side near the gym, the junction and the flower bed. Each pole blocks one grass tile. The original halo stays visible day and night.

The two houses and the school use the facade lighting for the `mado` material (light mask 1, ambient 0x7FFF). The original mask 4 with zero ambient rendered black panes in Black. The `h_mado` reflection texture and the archived models are unchanged.

The attached doors are static. The existing Black warps handle traversal. The Pokémon Center, interiors and building collision rectangles keep their original definitions. The former gym remains in the shared pack to preserve slot numbers and palette ordering elsewhere. Only the HeartGold gym appears on the map.
