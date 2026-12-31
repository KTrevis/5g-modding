-- Trade invalidates the outgoing handle. Only equip the partner in the
-- confirmed party slot. Never overwrite an item already held on arrival.
local gifts = {[29]=86, [83]=259, [114]=90, [124]=140}
return function(slot, species)
    local item = gifts[species]
    if not item or type(slot) ~= "number" then return end
    local partner = Mod.Game.GetPartyMember(slot)
    if partner and partner.species == species and partner.item == 0 then
        partner.item = item
    end
end
