/* The party record owns a copy of the empty letter. No spare heap is available. */
#include <assert.h>
#include <stdlib.h>
#include <string.h>
#include "poke_tool.h"
#include "poke_tool_types.h"
#include "poke_tool_param.h"
#include "mail.h"
#include "gfl_heap_wrap.h"

static struct PokemonParam copy;
static unsigned initialized, copied, recalculated;

struct Mail *MAIL_Create(int heap) { abort(); }
u32 GFL_HEAP_Free(void *block) { abort(); }

void MAIL_Init(struct Mail *mail)
{
    initialized++;
    mail->design = 0xff;
    mail->messageId = 0xffff;
}

void POKE_TOOL_SetPartyValue(struct PokemonParam *pp, u32 id, PokeToolArg value)
{
    if (id == POKE_TOOL_PARAM_MAIL) {
        pp->mail = *(const struct Mail *)value;
        copied++;
    }
}

void POKE_TOOL_RecalcParam(struct PokemonParam *pp)
{
    assert(pp->mail.design == 0xff && pp->mail.messageId == 0xffff);
    recalculated++;
    assert(copied == recalculated);
}

void POKE_TOOL_ClearPartyParam(struct PokemonParam *pp) { memset(pp, 0, sizeof(*pp)); }
void POKE_TOOL_SetupBoxParamEx(struct BoxPokemon *p, u16 s, u16 l, u64 ot, u32 ivs, u64 pid) {}
void POKE_CRYPTO_XorBlock(u16 *data, u32 size, u32 seed) {}
u32 POKE_TOOL_DecodeBoxParam(struct BoxPokemon *box) { return 0; }
u32 POKE_TOOL_EncodeBoxParam(struct BoxPokemon *box, u32 decoded) { return 0; }
u32 POKE_TOOL_GetBoxValue(struct BoxPokemon *box, u32 id, PokeToolArg arg) { return 0; }
struct PokemonParam *POKE_TOOL_Create(u16 s, u16 l, u64 ot, u16 heap) { return &copy; }

#include "constructors.h"

int main(void)
{
    struct PokemonParam mon;
    POKE_TOOL_SetupPartyParamEx(&mon, 79, 33, 0, 0, 0);
    struct PokemonParam *result = POKE_TOOL_CreateFromBoxParam(&mon, 4);
    assert(result == &copy);
    assert(initialized == 2 && copied == 2 && recalculated == 2);
}
