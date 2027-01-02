-- Black's PC (script member 868, entry at 0x1e) shares bank 314 across
-- regions. Match both the instruction offset and its original operands.
-- Never redirect mail, records, the storage commands or a native region.
local registry = require("mods.regions.registry")

local function install(profiles, regions)
    local active = {}
    for _, region in ipairs(regions) do
        local profile = profiles[region.id]
        if profile then
            assert(not region.native and region.dex == profile.dex, "invalid PC catalog for " .. region.id)
            active[region.id] = profile
        end
    end
    for id in pairs(profiles) do assert(active[id], "unregistered PC region " .. id) end

    local function current()
        return active[registry.GetRegion()]
    end

    Mod.OnScript("field", 175, function(cmd)
        if cmd.pc ~= 0xa2 - 0x1e or cmd.nargs ~= 6 or cmd:GetU16(0) ~= 3
            or cmd:GetU16(2) ~= 0xffff or cmd:GetU16(4) ~= 3 then return end
        local profile = current()
        if profile then cmd:SetU16(0, profile.start) end
    end)

    Mod.OnScript("field", 52, function(cmd)
        if cmd.pc ~= 0x5b6 - 0x1e or cmd.nargs ~= 4
            or cmd:GetU16(0) ~= 38 or cmd:GetU16(2) ~= 2 then return end
        local profile = current()
        if not profile then return end
        local count = 0
        for _, species in ipairs(profile.species) do
            local caught = Mod.Game.DexCaught(species)
            if caught ~= 0 and caught ~= 1 then
                cmd:SetU16(0, profile.start + 1)
                return
            end
            count = count + caught
        end
        cmd:SetU16(0, profile.start + 2 + count)
    end)

    -- The preceding message already contains the regional evaluation.
    -- Return to the PC menu without starting the cartridge's evaluation.
    Mod.OnScript("field", 28, function(cmd)
        if cmd.pc == 0x5bc - 0x1e and cmd.nargs == 2 and cmd:GetU16(0) == 10382 then
            return current() ~= nil
        end
    end)
end

return install --[[@as InstallRegionalPC]]
