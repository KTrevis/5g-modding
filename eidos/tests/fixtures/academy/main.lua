-- A single-room campaign on the cartridge map, with a private save namespace.
local services = require("mods.scenario-kit.services")
services.patrol = require("mods.actors.patrol")
services.combat = require("mods.battle-kit.orchestrate")
services.shop = require("mods.shop-kit.shop")
local Q, G = require("mods.scenario-kit.quest"), Mod.Game
local storage = require("mods.scenario-kit.storage")
local P = require("mods.progression-kit.progression")
local World = require("mods.world-kit.world")
local puzzle = require("mods.puzzle-kit.puzzle")
local actors = require("mods.actors.placement")
local Trainer = require("mods.trainer-kit.trainer")({})
local Gym = require("mods.gym-kit.gym")
local economy = require("mods.shop-kit.economy")
local battle = require("mods.battle-kit.battle")
local effects = require("mods.visual-effects.field")
local cutscene = require("mods.cutscene-kit.cutscene")
local roll = require("mods.adventure.encounters")
local pause = require("mods.ui-kit.pause")
local campus = require("mods.regions.region") {
    id="campus", name="Field Academy", native=true, startZone=391,
    zones={391}, towns={{zone=391,bit=1}}, outdoor={}, permits={},
}
Q.state(storage({class={fields={won="boolean",medal="boolean",credits="number"},
    defaults={credits=0}}}))
local state, zone = Q.data, campus.startZone
local wallet = economy.currency(state, "class.credits")
local exam = puzzle.group(state, {"class.won","class.medal"}, true)
local passed = P.define("class.pass", {{label="Earn the practice medal",test=exam.solved}})
local refresh = World.line(4,4,1,false,function() return not passed() end)
actors.onEnter(zone, refresh)

-- Three matching symbols on the practice reels determine the credit award.
local strip = {}
for i=1,21 do strip[i]=(i-1)%5+1 end
local reels = {strip,strip,strip}
local rules = require("mods.casino-kit.rules")({normal=reels,bonus=reels},{"Leaf","Drop","Flame"})
local leader = Gym.leader {
    id="class.won", region=campus, badge=0, retry="Talk to me to collect your medal.",
    challenge=function(actor)
        local pos = actor:Inspect()
        if not pos then return false end
        local species, level = roll({{10,7},{13,7}},{1,2})
        Q.say(battle.text("exam", "Show me how you handle a practice battle!"))
        return Trainer.fight(Q.map(zone):npc(pos.object), "Lee", 2, {{species,level,19,33}},
            {id="exam",after="Well played!"})
    end,
    receiveBadge=function()
        if state["class.medal"] then return true,false end
        if not economy.credit(wallet, rules.score({0,0,0},1)) then return false,false end
        state["class.medal"]=true
        return true,true
    end,
    earned=function()
        refresh()
        cutscene.wait(8)
        effects.run(40,function(t,rect)
            effects.star(rect,192,87-t/2,4,0xffdb63,255)
        end)
        Q.say("You earned the practice medal and " .. wallet.balance() .. " credits. The west lane is open!")
    end,
    after=function() Q.say("Your record is on the Academy page in the pause menu.") end,
}
actors.place {id="class.won",zone=zone,x=7,z=4,dir=2,sprite=11,talk=leader}
Trainer.watch(Q.map(zone),"class.won",7,4,2,3,leader)
pause.register {label="Academy",build=function()
    return {{label=campus.name,rows={{title=passed() and "Practice medal" or "Practice exam",
        subtitle=wallet.balance() .. " credits"}}}}
end}
Q.onReady(function()
    local current = G.Zone()
    if current and campus.contains(current) and G.PartyCount()==0 and G.GivePokemon(25,25) then
        G.GetPartyMember(1).move1=85
    end
end)
