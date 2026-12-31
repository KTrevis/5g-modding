local fields = {
    eastLawson="boolean", eastLaura="boolean", eastPearl="boolean", eastUpgrade="boolean",
    eastTM36="boolean", eastBigPearl="boolean", eastSun="boolean",
}
-- Double battles share the first partner's victory. Villagers and movable
-- stones are temporary. Only trainers, trees and pickups need save fields.
for group, ids in pairs({
    ["5N"]={1,2,3,4,5,6,7,8}, ["5V"]={2,3,4,5,6}, ["5M"]={1,2,3,4},
    ["6C"]={1,2,3,4,5,7,10,11}, ["6W"]={1,2,3,4,6,7,8}, ["6R"]={1,2,3,4,5,14,15},
}) do
    for _,id in ipairs(ids) do fields["east"..group..id]="boolean" end
end
for room=10,14 do fields["eastCave"..room]="boolean" end
return fields
