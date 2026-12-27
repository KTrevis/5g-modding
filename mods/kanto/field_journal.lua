local Q, items = require("mods.scenario-kit.quest"), require("items")
local s = Q.data
local function champion() return s.leagueChampion end
local notes = {
    {454, "Brock", 73, 84, 79, "Brock labels every stone in his garden. Even the one he uses to prop the gate open!", nil, 0},
    {455, "Fossils", 73, 18, 24, "Brock spent all afternoon digging out a tiny fossil. He carried it home in a matchbox."},
    {741, "The tide", 63, 16, 431, "Misty races the tide out to that reef each morning. Her Starmie sets the pace.", nil, 2},
    {469, "The cape", 14, 228, 28, "Misty showed me a map of the coast. She wants to swim from this cape to every port in Kanto.", nil, 3},
    {686, "Koga", 24, 9, 4, "Koga checks the Safari fences at dawn. The only tracks he leaves belong to his Pokémon.", nil, 3},
    {497, "Fuji", 29, 9, 12, "Nobody can tell me where Mr. Fuji was born. His oldest letters smell faintly of sea salt.", champion, 2},
    {473, "The club", 14, 36, 18, "The Trainers Club asked Lance for an autograph. He signed the back of their door!", champion, 2},
    {581, "The cape shop", 26, 11, 13, "Lance orders his capes here. The tailor keeps a fire extinguisher next to the fitting room.", champion, 2},
    {755, "Agatha", 46, 20, 14, "Agatha lets her ghosts rearrange the furniture. Even the cleaners carry a map.", champion},
    {755, "Dragon family", 31, 9, 12, "Lance's cousin sent him a practice schedule. He hasn't taken a day off since.", champion},
    {485, "The lab", 73, 20, 7, "Giovanni offered me a private laboratory. The contract never mentioned a way out."},
    {488, "The takeover", 73, 48, 9, "The first thing Giovanni ordered was a list of staff with keys. He forgot the cleaning crew."},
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
            Q.reward(50,"Rare Candy","Field Journal",items.keyItemJingle)
        else Q.say("Your journal is complete! Make space in your Bag for a prize.") end
    end
    if Q.ask("Field Journal: " .. #titles .. "/" .. #notes .. " interviews. Read a page?") ~= 1 then return end
    -- Limit each menu to six entries, including navigation.
    local start = 1
    while true do
        local labels = {}
        for i=start,math.min(start+4,#titles) do labels[#labels+1]=titles[i] end
        local nextPage = #titles > 5
        if nextPage then labels[#labels+1] = "More pages" end
        local choice = Q.choose("Field Journal",labels)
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
            Q.say("Added to the Field Journal: " .. note[2] .. ".")
        end
        readJournal()
    end
end
return {notes=notes, interview=interview}
