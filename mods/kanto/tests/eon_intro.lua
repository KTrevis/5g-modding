-- Run from the repository root with lua mods/kanto/tests/eon_intro.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local state, player, actor = {}, {}, {}
local spec, full, pos, gift, reward, released, departed
local config = require("quests.eon_config")
package.loaded["systems.field.field_lighting"] = {shot=function(x,z,_,play)
    assert(x==pos.x and z==pos.z)
    play(nil,nil,function() end)
end}
package.loaded["mods.cutscene-kit.cutscene"] = {animate=function(n,fn) for t=1,n do fn(t) end end}
package.loaded["characters.actors"] = {
    place=function(s) spec=s end,
    leave=function(npc,steps)
        assert(npc==actor and reward and released)
        local x,z=spec.x,spec.z
        for _,s in ipairs(steps) do
            for _=1,s.count do
                if s.dir==0 then z=z-1 elseif s.dir==1 then z=z+1 else assert(s.dir==3) x=x+1 end
                assert(x~=pos.x or z~=pos.z)
            end
        end
        assert(x==138 and z<=270)
        departed=true
    end,
}
function player:position() return pos end
function player:receiveItem(id)
    assert(id==config.stone and not gift)
    if full then return false end
    gift=true
    return true
end
package.loaded["zones.sevii.sevii_roamer"] = function()
    assert(gift and state.eonIntro and not released)
    released=true
end
Mod = {Field={OnActorUpdate=function() end}, Game={PlayCry=function(species) assert(species==380) end}}
package.loaded["mods.scenario-kit.quest"] = {
    data=state,player=player,say=function(text) assert(#text>0) end,
    reward=function(id) assert(gift and id==config.stone and not reward) reward=true end,
}
require("quests.eon_intro")
assert(spec.zone==545 and spec.sprite==config.steven and not spec.when())
state.leagueChampion=true
assert(spec.when())
pos={x=131,z=278}
full=true
spec.talk(actor)
assert(spec.when() and not (state.eonIntro or gift or released or reward or departed))
full=false
for _,p in ipairs({{x=129,z=278},{x=131,z=278},{x=130,z=279},{x=130,z=277}}) do
    pos=p
    gift,released,reward,departed,state.eonIntro=nil,nil,nil,nil,nil
    spec.talk(actor)
    assert(gift and released and reward and departed and not spec.when())
end
print("Vermilion Steven: Champion gate, full Bag, gift, roaming and departure OK")
