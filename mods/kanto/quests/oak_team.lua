-- Professor Oak's team, from the battle left unused in Red and Blue: Tauros,
-- Exeggutor, Arcanine, Gyarados and the first partner nobody chose. Dragonite
-- fills the sixth place. Without a valid choice,
-- returns nil.
-- Listed by the player's choice. The rival took the partner that beats it.
local partners = {
    {9, 90, 67, 56, 58, 411, 430, item = 158},      -- Blastoise, Torrent, Sitrus Berry
    {3, 90, 65, 437, 188, 89, 79, item = 158},      -- Venusaur, Overgrow, Sitrus Berry
    {6, 90, 66, 394, 337, 89, 14, item = 158},      -- Charizard, Blaze, Sitrus Berry
}
return function(choice)
    if not partners[choice] then return end
    return {
        {128, 88, 125, 34, 428, 157, 89, item = 270},  -- Tauros, Sheer Force, Life Orb
        {103, 88, 139, 433, 94, 437, 95, item = 158},  -- Exeggutor, Harvest, Sitrus Berry
        {59, 88, 22, 394, 245, 370, 261, item = 234},  -- Arcanine, Intimidate, Leftovers
        {130, 89, 153, 349, 127, 423, 444},            -- Gyarados, Moxie
        {149, 89, 136, 349, 200, 89, 245, item = 157}, -- Dragonite, Multiscale, Lum Berry
        partners[choice],
    }
end
