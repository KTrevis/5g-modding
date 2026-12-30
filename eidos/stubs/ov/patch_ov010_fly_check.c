/*
 * patches: src/game/ov010/move_pokemon.c MOVE_POKEMON_IsSkillBlocked
 * keeps declarations
 *
 * symbols:
 *   MOVE_POKEMON_GetSkillCheckFunc 0x0215F088 thumb ov010
 *
 * Party command 15 (Fly) is skill index 4. A custom destination picker
 * can serve outdoor zones missing from the native Fly table.
 */
struct FieldSkillInfo;
typedef int (*FlyCheck)(struct FieldSkillInfo *);
extern FlyCheck MOVE_POKEMON_GetSkillCheckFunc(const void *, int);
extern int bw_lua_custom_fly(int slot) __attribute__((weak));

int MOVE_POKEMON_IsSkillBlocked(int skill, struct FieldSkillInfo *info)
{
    /* A mod may revoke a command after the menu was built. */
    if ((unsigned int)skill >= 11) return 1;
    if (skill == 4 && bw_lua_custom_fly && bw_lua_custom_fly(-1)) return 0;
    FlyCheck check = MOVE_POKEMON_GetSkillCheckFunc(info, skill);
    return check ? check(info) : 1;
}
