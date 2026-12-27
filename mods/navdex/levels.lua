-- One search level per species, kept in the save and shared by every zone.
-- It only rises, by one for each battle that follows a search.
local MAX = 65535
local counts, given = {}, false
local levels = {}

levels.rewards = {
    {level=10, name="Ability", detail="Shown before battle", unlocked="Ability unlocked!"},
    {level=20, name="IV stars", detail="Shown before battle", unlocked="IV stars unlocked!"},
    {level=30, name="Perfect IV", detail="One stat always at 31", unlocked="Perfect IV unlocked!"},
    {level=40, name="Hidden Ability", detail="20% chance", unlocked="Hidden Ability unlocked!"},
    {level=50, name="Shiny", detail="Odds x2", unlocked="Shiny odds doubled!"},
}
levels.short = {[10]="shows Ability", [20]="shows IV stars", [30]="perfect IV",
    [40]="Hidden Ability", [50]="Shiny odds x2"}

function levels.get(species) return counts[species] or 0 end

function levels.next(level)
    for _, reward in ipairs(levels.rewards) do
        if level < reward.level then return reward end
    end
    return nil
end

function levels.gain(species)
    local level = math.min(MAX, levels.get(species) + 1)
    counts[species] = level
    for _, reward in ipairs(levels.rewards) do
        if level == reward.level then return level, reward end
    end
    return level
end

function levels.given() return given end
function levels.give() given = true end

-- "N1", whether the item was handed over, then one record per species.
function levels.encode()
    local ids = {}
    for species in pairs(counts) do ids[#ids+1] = species end
    table.sort(ids)
    local out = {("<c2B"):pack("N1", given and 1 or 0)}
    for _, species in ipairs(ids) do out[#out+1] = ("<I2I2"):pack(species, counts[species]) end
    return table.concat(out)
end

function levels.decode(bytes)
    counts, given = {}, false
    if bytes == "" then return true end
    if bytes:sub(1, 2) ~= "N1" or #bytes < 3 or (#bytes - 3) % 4 ~= 0 then return false end
    given = bytes:byte(3) == 1
    for pos = 4, #bytes, 4 do
        local species, level = ("<I2I2"):unpack(bytes, pos)
        counts[species] = level
    end
    return true
end

return levels
