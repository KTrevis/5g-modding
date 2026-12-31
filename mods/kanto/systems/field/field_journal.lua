local L = require("campaign.kanto_text")
local Q, items = require("mods.scenario-kit.quest"), require("data.items")
local s = Q.data
local function champion() return s.leagueChampion end
local notes = {
    {454, L("field_journal.brock"), 73, 84, 79, L("field_journal.brock_labels_every_stone_in_his"), nil, 0},
    {455, L("field_journal.fossils"), 73, 18, 24, L("field_journal.brock_spent_all_afternoon_digging_out")},
    {741, L("field_journal.the_tide"), 63, 16, 431, L("field_journal.misty_races_the_tide_out_to"), nil, 2},
    {469, L("field_journal.the_cape"), 14, 228, 28, L("field_journal.misty_showed_me_a_map_of"), nil, 3},
    {686, L("field_journal.koga"), 24, 9, 4, L("field_journal.koga_checks_the_safari_fences_at"), nil, 3},
    {497, L("field_journal.fuji"), 29, 9, 12, L("field_journal.nobody_can_tell_me_where_mr"), champion, 2},
    {473, L("field_journal.the_club"), 14, 36, 18, L("field_journal.the_trainers_club_asked_lance_for"), champion, 2},
    {581, L("field_journal.the_cape_shop"), 26, 11, 13, L("field_journal.lance_orders_his_capes_here_the"), champion, 2},
    {755, L("field_journal.agatha"), 46, 15, 16, L("field_journal.agatha_lets_her_ghosts_rearrange_the"), champion},
    {755, L("field_journal.dragon_family"), 31, 8, 22, L("field_journal.lances_cousin_sent_him_a_practice"), champion},
    {485, L("field_journal.the_lab"), 73, 20, 7, L("field_journal.giovanni_offered_me_a_private_laborator")},
    {488, L("field_journal.the_takeover"), 73, 48, 9, L("field_journal.the_first_thing_giovanni_ordered_was")},
}
-- Island interviews can be added later. They do not delay the original
-- Kanto reward on saves with all mainland interviews complete.
local mainlandMask = (1 << #notes) - 1
local function readJournal()
    local titles, pages = {}, {}
    for i, note in ipairs(notes) do
        if (s.fieldNotes or 0) & (1 << (i-1)) ~= 0 then
            titles[#titles+1], pages[#pages+1] = note[2], note[6]
        end
    end
    if (s.fieldNotes or 0) & mainlandMask == mainlandMask and not s.journalPrize then
        if Q.player:receiveItem(50) then
            s.journalPrize = true
            Q.reward(50,L("field_journal.rare_candy"),L("field_journal.field_journal"),items.keyItemJingle)
        else Q.say(L("field_journal.your_journal_is_complete_make_space")) end
    end
    if Q.ask(L("field_journal.field_journal_1_2_interviews_read", #titles, #notes)) ~= 1 then return end
    -- Limit each menu to six entries, including navigation.
    local start = 1
    while true do
        local labels = {}
        for i=start,math.min(start+4,#titles) do labels[#labels+1]=titles[i] end
        local nextPage = #titles > 5
        if nextPage then labels[#labels+1] = L("field_journal.more_pages") end
        local choice = Q.choose(L("field_journal.field_journal"),labels)
        if not choice or choice < 1 then return end
        if not nextPage or choice < #labels then return Q.say(pages[start+choice-1]) end
        start = start+5 > #titles and 1 or start+5
    end
end
local function interview(i, original)
    local note = notes[i]
    return function()
        if original then original() end
        if note[7] and not note[7]() then return end
        Q.say(note[6])
        if not s.beatCeruleanRival then return end
        local bit = 1 << (i-1)
        if (s.fieldNotes or 0) & bit == 0 then
            s.fieldNotes = (s.fieldNotes or 0) | bit
            Q.say(L("field_journal.added_to_the_field_journal_1", note[2]))
        end
        readJournal()
    end
end
return {notes=notes, interview=interview}
