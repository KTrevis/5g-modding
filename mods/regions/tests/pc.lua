-- Run with lua mods/regions/tests/pc.lua from the repository root.
local hooks, zone, caught = {}, 439, {}
local owners = {[439]="kanto", [900]="islands", [1]="cartridge"}
package.loaded["mods.regions.registry"] = {GetRegion=function() return owners[zone] end}
Mod = {
    Game = {DexCaught=function(id) return caught[id] or 0 end},
    OnScript=function(vm, opcode, fn)
        assert(vm == "field" and not hooks[opcode])
        hooks[opcode] = fn
    end,
}
local profiles = {
    islands = {dex="shared", start=41, species={25, 501, 6}},
    kanto = {dex="kanto", start=47, species={1, 25, 151}},
}
local install = require("mods.regions.pc")
local regions = {{id="kanto", dex="kanto"}, {id="islands", dex="shared"}, {id="cartridge", native=true}}
assert(not pcall(install, profiles, {regions[1]}))
assert(not pcall(install, profiles, {regions[1], {id="islands", dex="wrong"}}))
install(profiles, regions)

local function command(op, offset, arg, replaced, second)
    local cmd = {pc=offset-0x1e, nargs=op == 175 and 6 or op == 28 and 2 or 4}
    function cmd:GetU16(pos)
        assert(pos < self.nargs)
        if pos == 0 then return arg end
        if pos == 2 then return second or (op == 175 and 0xffff or 2) end
        assert(pos == 4)
        return 3
    end
    function cmd:SetU16(pos, value) assert(pos == 0) arg = value end
    assert((hooks[op](cmd) == true) == (replaced == true))
    return arg
end

local function check(storage, report, regional)
    assert(command(175, 0xa2, 3) == storage)
    assert(command(52, 0x5b6, 38) == report)
    command(28, 0x5bc, 10382, regional)
    assert(command(52, 0x5b6, 26) == 26) -- Player's mailbox
    assert(command(52, 0x72, 38) == 38)
    assert(command(175, 0xa2, 3, false, 0) == 3)
    assert(command(52, 0x5b6, 38, false, 1) == 38)
    command(28, 0x5bc, 10381)
end
local kanto, islands = profiles.kanto.start, profiles.islands.start
check(kanto, kanto + 2, true)
caught = {[25]=1, [501]=1}
check(kanto, kanto + 3, true)
zone = 900
check(islands, islands + 4, true)
caught[6] = -1
check(islands, islands + 1, true)
zone = 1
check(3, 38, false)
zone = 999
check(3, 38, false)
