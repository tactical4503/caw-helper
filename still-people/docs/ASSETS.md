# Assets

Source plates are in `assets/source/higgsfield`; `tools/build_atlases.py` cuts them into `assets/tex`. Job IDs belong to the author's Higgsfield account.

| Plate | Job |
|---|---|
| Painted colour atlas | 42892420-7216-4a1d-a306-761fd3bc857f |
| Fixtures | 95f35828-177c-4079-a7cd-81caf656a3b6 |
| Greyscale materials | c6746827-0b1a-487d-bccb-b8e43d2bbb37 |
| Interface reference | 5d504f60-a3a8-4d0c-bceb-7df60960569b |
| Carbon paper, form, vacancy sign, desk | 03ce5541-66d5-4098-a795-6c6f0f8470cf, e9cdabd5-07e7-46e4-a102-2bd5a41380b9, efd7a8a8-1fe9-4bc2-a78d-61261868b0ad, 7d47f756-8d67-4d26-87fb-a9c37d67dc49 |
| Icons 2 | 05ded6e7-3b16-41bb-a959-cc2a214a07e8 |
| Fabrics 2, skins and emblems | 2be58880-3468-420a-ba8e-758cc3bba93d, 6be49bab-e055-4595-a740-d470536d37ba |
| Exterior 2, interior 2, fixtures 2 | 4c99d4d5-f8f0-4d80-9e14-5f6bc97a317a, 0bf2f12a-baa0-4438-925d-d6d3f1f26f7a, a5103a76-1fbe-4987-a465-e9ac58d8ece6 |
| Street, wardrobe, rivals references | 75581675-9122-4bdd-9d9d-a74a105acda1, 6a864f64-3f2f-49c8-be67-0fb5a21f40fd, 38058997-5b5a-4c03-ab2a-7a5cc7bc555b |
| Day sky, newspaper, law icons | 77da51a1-4a26-4fa3-931c-991062a75e26, 964c345f-0120-4286-91e7-a28bef3ba539, 217f355a-28f3-4945-a5db-abba62be72fe |
| Materials 2 | 75a6647c-44bb-4114-9c42-ef81c61ae8ea |
| Patterns A, B | b16c0373-a2f6-4071-b105-101d6791e5fb, d12af4c4-e640-48ba-863b-5864afd34d87 |
| Face paint A, B | d7daf073-bc88-4cb8-be84-b5c0db3cdb7f, a63b79c3-5815-4f8f-b2f4-e165284f444f |
| Eyes 2, mouths 2 | e25e71e5-bb39-4c2e-b978-45f57fd1f02a, 968de3e5-f990-4c55-8bd3-31fc53b52422 |
| Silhouette and hair references | 47762ca4-e7d6-488c-8610-8c144de6702d, 58ea9b0a-2490-4469-8b0e-32e4be30c5ba |
| Shop signs and shop windows (town overhaul) | c4a234b6-dcbe-4987-b80a-2b238f85ee13 |
| Powers and kinds icons | 4ccd391a-0798-4f6c-abf3-4bbbf70b96de |
| Ability and class cards (`hf_cards1` to `4`) | job IDs not recorded |
| Paper, folder and record plates for the 0.5.1 interface | 9e0d126c-252f-4568-9c4a-212d4504090a, c4b2c305-fa05-4326-9dbf-4b4ae21e971e |
| Room and street dressing, sheets 1 and 2 | 8b4c666a-9d79-4b5f-aa37-dfc1662ef24d, af2051ff-083f-4144-bbf1-a6e04a6faedd |
| Prison and records walls (`hf_prison`) | d0e2e64b-8dce-4707-980b-1da998482998 |

Plates not listed (first exterior, interior, foliage, patterns, signs, optics, machines, faces, night, dusk and dawn skies) came from the same account; their job IDs were not recorded.

| Made here | By |
|---|---|
| `models/gear.glb` (268 parts), `models/props.glb` | `tools/blender/gear.py`, `gear_more.py`, `props.py` |
| Prison props: `cell_toilet`, `tripod_camera`, `laundry_cart`, `grille_hatch`, `mic_desk`; the things abilities put in the world | `tools/blender/props.py` |
| Ability and class data, `data/` | `tools/abilities.py` |
| `audio/*` (sound, music, ambience) | `tools/make_audio.py`, synthesised |
| `nav.res` | `tools/bake_nav.tscn` |
| Item pictures | photographed from the models in game, or painted icons |

- Studio, counter, cell and October props (`tools/blender/stage_props.py`, run by `props.py`): made for this game, saved in `assets/models/props.glb`.
