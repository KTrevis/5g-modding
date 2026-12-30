/*
 * sdk/party_commands.h -- the commands the port adds to the field menu's
 * party list: REMEMBER, for mods that ask for it, and Fly for a member that
 * has not learned it (sdk/party_commands.c).
 */
#ifndef BW_PARTY_COMMANDS_H
#define BW_PARTY_COMMANDS_H

#include "types.h"

/* The entries' ids in the list's menu, after the egg's (sdk/egg_menu.h).
 * REMEMBER is also the command the list closes with. */
#define BW_PARTY_CMD_REMEMBER 0x70
#define BW_PARTY_CMD_FLY      0x71

/* 1 while the field menu runs its party list: the other lists (a trade, an
 * item, the Union Room) have nowhere to go on to. */
void bw_party_commands_field(int open);

/* 1 when the entry belongs in the menu of this party record. */
int bw_party_commands_remember(const void *mon);
int bw_party_commands_fly(void *mon);

/* The words of an entry, as UTF-16 with its end (0xFFFF): how many units
 * before the end, 0 for an id that is not one of these. */
int bw_party_commands_label(int id, u16 *units, int cap);

#endif
