-- Run lua mods/kanto/tests/firered.lua from the repository root.
-- Regenerate with ./scripts/assets/game-assets prepare and python3 mods/kanto/tools/firered.py /path/to/pret/pokefirered (English Black).
local root = "mods/kanto/tests/firered/"
local reference = dofile(root.."parties.lua")
local collect = dofile(root.."collect.lua")
local exceptions = {
    beatPewterHiker = "Optional Hiker beside the central path of Pewter Gym.",
    ["museum-steven"] = "Optional postgame challenge with a Hoenn team.",
    beatRoute21Trainer4 = "Gus is an extra swimmer. Chase has no event on either Route 21 map.",
    ["sevii_north-Fern"] = "Original e-Reader guest on Seven Island.",
    ["silph-executives"] = "Rocket trio replaces the Silph rival duel.",
}
for choice=1,3 do
    exceptions["red-forest"..choice] = "Original Red encounter in Viridian Forest."
    exceptions["red-mansion"..choice] = "Original Red encounter in Pokémon Mansion."
    exceptions["red-ship"..choice] = "Original Red encounter on the S.S. Anne."
end
local mapping, seen, used = {}, {}, {}
for line in io.lines(root.."trainers.tsv") do
    local id, key = line:match("^([^\t]+)\t(%S+)$")
    assert(id and not mapping[id], line)
    assert(key=="-" and exceptions[id] or reference[key] and not used[key], line)
    mapping[id], used[key] = key, true
end
local teams, changed, errors, skipped, bugs = 0, 0, 0, 0, 0
collect(function(file,id,name,party,spec)
    local key = assert(mapping[id],file.." unmapped trainer "..id)
    assert(not seen[id], "duplicate trainer "..id)
    seen[id] = true
    if key=="-" then skipped=skipped+1 return end
    if key:find("^BUG_CATCHER_") then
        assert(spec and spec.class==127 and spec.sprite==0x3129, id.." is not a Bug Catcher")
        bugs = bugs+1
    end
    local before = errors
    local function compare(i, field, expected, actual)
        if expected==actual then return end
        errors=errors+1
        print(("%s %s (%s) #%d %s: expected %s, got %s"):format(id,name,key,i,field,expected,actual))
    end
    local expected=reference[key]
    compare(0,"party size",#expected,#party)
    for i=1,math.min(#expected,#party) do
        local m,r=party[i],expected[i]
        compare(i,"species",r[1],m[1])
        compare(i,"level",r[2],m[2])
        if m[3]~=r[3][1] and (not r[3][2] or m[3]~=r[3][2]) then
            compare(i,"ability",table.concat(r[3],"/"),m[3])
        end
        compare(i,"item",r[4],m.item or 0)
        for j=1,4 do compare(i,"move "..j,r[j+4] or 0,m[j+3] or 0) end
    end
    teams=teams+1
    if errors>before then changed=changed+1 end
end)
for id in pairs(mapping) do assert(seen[id],"missing trainer "..id) end
print(("FireRed: %d differences in %d/%d parties, %d exceptions"):format(errors,changed,teams,skipped))
assert(errors==0 and bugs==18)
