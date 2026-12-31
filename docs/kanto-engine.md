# Kanto dependencies in Eidos

This inventory separates campaign data embedded in the engine from product
integration in clients. The suggested changes are independent of the Lua layout.

## Engine and SDK

| Feature | Current dependency | Suggested boundary |
| --- | --- | --- |
| Language and translation credits | [Boot](../eidos/engine/boot/run.c) opens a catalog only for campaign `kanto`. [Settings](../eidos/engine/platform/settings.c) persist the language under `Kanto`. [Catalog code](../eidos/sdk/mod_strings.c) lists the supported languages. | Open the active campaign's catalog. Migrate the existing preference when adding campaign-specific settings. |
| Map edges | [Field rendering](../eidos/sdk/field_clouds.c) checks for `kanto-lab`. [Margin selection](../eidos/sdk/field_margins.inc) maps zone IDs to scenery. | Supply zone assignments in a campaign table. Keep rendering in the SDK. |
| Battle cameras | [Battle spots](../eidos/engine/world/battle_spots.tsv) includes Kanto zones in the [compiled table](../eidos/engine/world/bmap_spots.c). | Load additional camera rows by campaign and zone. Preserve Black's original table. |
| Followers | [Overworld sprites](../eidos/sdk/ow_sprites.c) use the filename `kanto.followers` to locate the pack and select its format. | Let the follower mod declare a path and format. Keep the HGSS decoder shared. |

## Clients and distribution

| Feature | Current dependency | Suggested boundary |
| --- | --- | --- |
| Crash reports | [Lua bindings](../eidos/sdk/lua/runtime.c) check the namespace. The [host bridge](../eidos/host/lua_bridge.c) handles `kanto.privacy`. [Reports](../eidos/host/reports.c) implement consent. | Keep permissions and user consent under native control when separating the product integration. |
| Startup and updates | [Host startup](../eidos/host/main.c), [channel setup](../eidos/host/kanto_channel.c), [build configuration](../eidos/host/kanto.cmake) and [launcher import](../eidos/launcher/src-tauri/src/heartgold.rs) implement Kanto distribution. | Keep distribution-specific steps in the Kanto client. |
| Web player | The [worker](../eidos/web/worker.js) selects Black or Kanto. The [resource loader](../eidos/web/library.js) uses fixed mod paths. | Supply the profile and resource paths with the distribution manifest. |

The save directory already uses the campaign ID in [boot](../eidos/engine/boot/run.c).
The [map API](../eidos/sdk/lua/objects.lua) and [mod tables](../eidos/sdk/mod_table.c)
also provide shared mechanisms for regions and fishing data.
