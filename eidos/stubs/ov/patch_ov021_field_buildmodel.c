/*
 * patches: src/game/ov021/field_buildmodel.c FIELD_BUILDMODEL_CreateNodeNearPos
 * keeps declarations
 *
 * A door already owned by an animation still matches the proximity
 * search. GetEntryAnimKind uses its saved model ID, but CreateNodeFromEntry
 * indexes modelInfos with the live ID, which is ~0 while hidden. Leave
 * that node in charge and let the entrance use its no-model steps.
 */
typedef struct BuildModelMan BuildModelMan;
typedef struct BuildModelNode BuildModelNode;
struct VecFx32;

/* Prefixes from ov021/field_buildmodel.c. CreateModels and CreateAnimSets
 * use the same model count for the resources and the handle table. */
typedef struct BuildModelEntry {
    void *object;
    int savedWord;
    unsigned short index, visible;
    struct BuildModelInstance { unsigned int modelId; } *instance;
} BuildModelEntry;

typedef struct BuildModelHandleTable {
    void *handles;
    unsigned int count;
} BuildModelHandleTable;

extern BuildModelHandleTable *FIELD_BUILDMODEL_GetHandleTable(BuildModelMan *man);
extern BuildModelEntry *FIELD_BUILDMODEL_GetFirstEntryNearPos(BuildModelMan *man, int kind, const struct VecFx32 *pos);
extern BuildModelNode *FIELD_BUILDMODEL_CreateNodeFromEntry(BuildModelMan *man, BuildModelEntry *entry);

BuildModelNode *FIELD_BUILDMODEL_CreateNodeNearPos(BuildModelMan *man, int kind, const struct VecFx32 *pos)
{
    BuildModelEntry *entry = FIELD_BUILDMODEL_GetFirstEntryNearPos(man, kind, pos);
    if (!entry || !entry->instance || !entry->visible)
        return 0;
    BuildModelHandleTable *table = FIELD_BUILDMODEL_GetHandleTable(man);
    if (!table->handles || entry->instance->modelId >= table->count)
        return 0;
    return FIELD_BUILDMODEL_CreateNodeFromEntry(man, entry);
}
