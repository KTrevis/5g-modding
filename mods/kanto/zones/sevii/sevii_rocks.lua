local L = require("campaign.kanto_text")
local Q, actors = require("mods.scenario-kit.quest"), require("characters.actors")
local moves, M = require("systems.field.field_moves"), require("mods.actors.patrol").Move
local step = {[0]=M.up,M.down,M.left,M.right}
local cleared, registered = {}, {}
local function reset() cleared={} end
Mod.On("route.change",reset)
Mod.On("game.new",reset)
Mod.On("save.load",reset)
local function rock(zone, line, x, z, push)
    if not registered[zone] then
        registered[zone]=true
        actors.onEnter(zone,function()
            if cleared[zone] then return end
            local p=Q.player:position()
            if not p then return false end
            -- A save can resume on the original tile of a removed rock.
            cleared[zone]={start=p}
        end)
    end
    actors.place {zone=zone,id="sevii-rock-"..line,sprite=206,x=x,z=z,dir=1,
        when=function()
            local visit=cleared[zone]
            return visit and visit.start and (visit.start.x~=x or visit.start.z~=z) and not visit[line]
        end,
        talk=function(actor)
            if push then
                local dir=Mod.Game.GetPlayerFacing()
                if moves.strength(L("sevii_rocks.push_this_boulder_with_strength")) and not Q.walk(actor,{step[dir](1)},120) then
                    Q.say(L("sevii_rocks.theres_no_room_to_move_it"))
                end
                return
            end
            local mon,slot=moves.user(249)
            if not mon then
                Q.say(slot=="badge" and L("sevii_rocks.you_need_the_marsh_badge_to")
                    or L("sevii_rocks.a_pok_mon_could_shatter_this"))
                return
            end
            if moves.use(mon,slot,L("sevii_rocks.rock_smash"),L("sevii_rocks.use_rock_smash")) and actor:Despawn() then
                cleared[zone][line]=true
            end
        end}
end

-- The second argument identifies the placement in sevii-islands.md.
-- The boulder at line 2747 is part of the Ruby scene in sevii_ember.
rock(870, 2560, 25, 50, true)
rock(870, 2561, 20, 51, true)
rock(870, 2562, 39, 19, true)
rock(870, 2565, 38, 19, true)
rock(870, 2566, 38, 22, true)
rock(870, 2558, 32, 46, false)
rock(870, 2559, 33, 47, false)
rock(870, 2563, 37, 19, false)
rock(870, 2564, 39, 20, false)
rock(870, 2567, 21, 44, false)
rock(870, 2568, 22, 45, false)
rock(880, 2738, 10, 8, true)
rock(880, 2739, 26, 16, true)
rock(880, 2740, 28, 12, true)
rock(880, 2741, 7, 6, false)
rock(880, 2742, 4, 7, false)
rock(880, 2743, 6, 10, false)
rock(880, 2744, 7, 10, false)
rock(880, 2745, 4, 9, false)
rock(880, 2746, 5, 6, false)
rock(813, 2799, 13, 26, false)
rock(810, 3985, 40, 113, false)
rock(810, 3986, 43, 104, false)
rock(810, 3987, 44, 105, false)
rock(810, 3988, 42, 104, false)
rock(810, 3989, 41, 114, false)
rock(810, 3990, 47, 84, false)
rock(810, 3991, 41, 93, false)
rock(810, 3992, 47, 83, false)
rock(810, 3993, 47, 82, false)
rock(810, 3994, 50, 120, false)
rock(810, 3995, 42, 95, false)
rock(810, 3996, 41, 119, false)
rock(810, 3997, 50, 121, false)
rock(879, 4341, 16, 16, false)
rock(879, 4342, 18, 15, false)
rock(877, 4350, 17, 14, false)
rock(874, 4359, 16, 17, true)
rock(874, 4360, 15, 17, true)
rock(874, 4361, 14, 16, true)
rock(874, 4362, 14, 15, true)
rock(875, 4423, 20, 17, false)
rock(875, 4424, 25, 22, false)
rock(875, 4425, 22, 18, false)
rock(875, 4426, 21, 13, false)
rock(875, 4427, 23, 21, false)
rock(876, 4435, 11, 12, false)
rock(876, 4436, 11, 15, false)
rock(876, 4437, 13, 16, false)
rock(876, 4438, 15, 18, false)
rock(878, 4446, 17, 13, true)
rock(878, 4447, 20, 15, true)
rock(878, 4448, 20, 12, true)
rock(878, 4449, 12, 18, false)
rock(878, 4450, 9, 18, false)
rock(878, 4451, 12, 15, false)
rock(878, 4452, 13, 15, false)
rock(872, 4460, 48, 16, false)
rock(872, 4461, 41, 14, false)
rock(872, 4462, 23, 28, false)
rock(872, 4463, 21, 32, false)
rock(872, 4464, 21, 30, false)
rock(872, 4465, 15, 47, false)
rock(872, 4466, 17, 44, false)
rock(872, 4467, 15, 43, false)
rock(872, 4468, 23, 35, false)
rock(816, 7134, 77, 137, true)
rock(816, 7139, 81, 137, true)
rock(816, 7133, 67, 131, false)
rock(816, 7135, 71, 134, false)
rock(816, 7136, 76, 137, false)
rock(816, 7137, 79, 136, false)
rock(816, 7138, 80, 137, false)
rock(816, 7140, 75, 121, false)

return rock
