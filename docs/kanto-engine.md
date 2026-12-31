# Kanto dependencies in Eidos

## Campaign configuration

- [Boot](../eidos/engine/boot/run.c) opens the active campaign's catalog.
  [languages.txt](../mods/kanto/languages.txt) defines the base language,
  labels and order. [Settings](../eidos/engine/platform/settings.c) store
  language codes by campaign ID and read the legacy Kanto preference.
- [Follower rows](../mods/followers/eidos/tables/overworld.txt) declare the
  archive path and format. The [SDK](../eidos/sdk/ow_sprites.c) shares the
  HGSS decoder across mods.
- [Kanto](../mods/kanto/campaign/services.lua) provides patrols, battles,
  shops and optional debugging to [scenario-kit](../mods/scenario-kit/services.lua)
  before loading scenes. The [dependency test](../eidos/tests/test_mod_graph.py)
  checks both mandatory dependencies and optional Lua imports for cycles.

## Clients and distribution

| Feature | Current dependency | Suggested boundary |
| --- | --- | --- |
| Crash reports | [Lua bindings](../eidos/sdk/lua/runtime.c) check the namespace. The [host bridge](../eidos/host/lua_bridge.c) handles `kanto.privacy`. [Reports](../eidos/host/reports.c) implement consent. | Keep permissions and user consent under native control when separating the product integration. |
| Startup and updates | [Host startup](../eidos/host/main.c), [channel setup](../eidos/host/kanto_channel.c), [build configuration](../eidos/host/kanto.cmake) and [launcher import](../eidos/launcher/src-tauri/src/heartgold.rs) implement Kanto distribution. | Keep distribution-specific steps in the Kanto client. |
| Web player | The [worker](../eidos/web/worker.js) selects Black or Kanto. The [resource loader](../eidos/web/library.js) uses fixed mod paths. | Supply the profile and resource paths with the distribution manifest. |

The save directory already uses the campaign ID in [boot](../eidos/engine/boot/run.c).
The [map API](../eidos/sdk/lua/objects.lua) and [mod tables](../eidos/sdk/mod_table.c)
also provide shared mechanisms for regions and fishing data.


## Campaign-owned scenery

- [Battle cameras](../mods/kanto/eidos/tables/battle_spots.txt) load from the
  active campaign. See the [editor and file format](../eidos/docs/battle-backdrop.md).
- [Map margins](../mods/kanto/field_margins.txt) assign scenery to outdoor zones.
  [Field services](../mods/kanto/systems/field/field_services.lua) publish the
  table at initialization. The renderer ignores missing or invalid codes and
  leaves the original 427 zones alone.
