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
local profiles = dofile("mods/kanto/generated/pc.lua")
profiles.islands = {start=195, species={25, 501, 6}}
require("mods.regions.pc")(profiles)

local function command(op, offset, arg, replaced)
    local cmd = {pc=offset-0x1e, nargs=op == 28 and 2 or 4}
    function cmd:GetU16(pos) assert(pos == 0) return arg end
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
    command(28, 0x5bc, 10381)
end
check(41, 43, true)
caught = {[25]=1, [501]=1}
check(41, 44, true)
zone = 900
check(195, 199, true)
caught[6] = -1
check(195, 196, true)
zone = 1
check(3, 38, false)
zone = 999
check(3, 38, false)
