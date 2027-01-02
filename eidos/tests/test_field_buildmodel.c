/* A second entrance must not attach to a door owned by another node. */
#include "../stubs/ov/patch_ov021_field_buildmodel.c"

static struct BuildModelInstance instance;
static BuildModelEntry door = {.instance = &instance};
static BuildModelHandleTable table = {&instance, 2};
static struct BuildModelNode { int attachments; } node;

BuildModelHandleTable *FIELD_BUILDMODEL_GetHandleTable(BuildModelMan *man)
{
    return &table;
}

BuildModelEntry *FIELD_BUILDMODEL_GetFirstEntryNearPos(BuildModelMan *man, int kind, const struct VecFx32 *pos)
{
    return kind == 1 ? &door : 0;
}

BuildModelNode *FIELD_BUILDMODEL_CreateNodeFromEntry(BuildModelMan *man, BuildModelEntry *entry)
{
    node.attachments++;
    entry->savedWord = entry->instance->modelId;
    entry->instance->modelId = ~0u;
    entry->visible = 0;
    return &node;
}

int main(void)
{
    door.visible = 1;
    instance.modelId = 1;
    if (!FIELD_BUILDMODEL_CreateNodeNearPos(0, 1, 0)) return 1;
    if (FIELD_BUILDMODEL_CreateNodeNearPos(0, 1, 0)) return 2;
    if (node.attachments != 1 || door.savedWord != 1 || instance.modelId != ~0u) return 3;

    door.visible = 1;
    if (FIELD_BUILDMODEL_CreateNodeNearPos(0, 1, 0)) return 4;
    instance.modelId = table.count;
    if (FIELD_BUILDMODEL_CreateNodeNearPos(0, 1, 0)) return 5;
    instance.modelId = door.savedWord;
    table.handles = 0;
    if (FIELD_BUILDMODEL_CreateNodeNearPos(0, 1, 0)) return 6;
    table.handles = &instance;
    if (!FIELD_BUILDMODEL_CreateNodeNearPos(0, 1, 0)) return 7;
    return node.attachments != 2;
}
