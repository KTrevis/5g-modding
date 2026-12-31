local enter, idle, shells, attempts, capacity
package.loaded["mods.scenario-kit.quest"] = {
    map=function(zone)
        assert(zone == 746)
        return {
            onEnter=function(_, f) enter=f end,
            onIdle=function(_, f) idle=f end,
        }
    end,
}
Mod = {Game={PoseDecoration=function() end}}
package.loaded["mods.actors.patrol"] = {
    SpawnNPC=function(s)
        attempts = attempts+1
        assert(s.id == "seafoam-shellder-"..attempts)
        assert(s.decoration and s.sprite == 4187 and s.zone == 746)
        assert(s.z == 18 and s.x >= 19 and s.x <= 24)
        if attempts > capacity then return nil, "full" end
        local shell = {}
        function shell:Pose(dir, dx, dy, dz, animate)
            assert(dx == 0 and math.abs(dz) < 128 and math.type(dy) == "integer")
            assert(dir == 0 or dir == 1)
            assert(animate == (dir == 1))
            self[#self+1] = dir..","..dy..","..dz
            self[dir == 1 and "open" or "closed"] = true
        end
        shells[attempts] = shell
        return shell
    end,
}
dofile("mods/kanto/zones/seafoam/resident_seafoam.lua")
for _, n in ipairs({3, 0, 1, 3}) do
    shells, attempts, capacity = {}, 0, n
    enter()
    for _ = 1,480 do idle() end
    assert(attempts == 3 and #shells == n)
    for _, shell in ipairs(shells) do
        assert(shell.open and shell.closed and #shell == 480)
        for t = 1,240 do assert(shell[t] == shell[t+240]) end
    end
end
print("Seafoam Shellder OK")
