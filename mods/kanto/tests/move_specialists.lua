-- Run from the repository root with lua mods/kanto/tests/move_specialists.lua.
package.path = "mods/kanto/?.lua;" .. package.path
local answer, choice, valid, compatible, last = 1, 2, true, true
local mon = {species=25, form=0, isEgg=0, move1=15, move2=85, move3=45, move4=10,
    pp1=14, pp2=9, pp3=28, pp4=33, ppUp1=0, ppUp2=3, ppUp3=2, ppUp4=1,
    Name=function() return "Sparky" end, IsValid=function() return valid end}
local Q = {
    data={}, say=function(line) last=line end,
    ask=function(prompt) return prompt:find("^Forget") and answer or 1 end,
    choose=function(_, options) assert(options[1]:find("Cut")) return choice end,
    choosePokemon=function(_, label) if label(mon) then return mon end return nil, "empty" end,
}
package.loaded["mods.scenario-kit.quest"] = Q
Mod = {Game={
    MoveName=function(id) return ({[15]="Cut", [85]="Thunderbolt", [45]="Growl", [10]="Scratch"})[id] end,
    GetMove=function(id) assert(id==86) return {pp=20} end,
    SpeciesLearns=function(species, form, move, level)
        assert(species==25 and form==0 and move==86 and level==0)
        return compatible and 2 or -1
    end,
}}
local moves = require("characters.move_specialists")
answer=0
moves.forget()
assert(mon.move2==85 and mon.ppUp2==3)
answer,valid=1,false
moves.forget()
assert(mon.move2==85)
valid=true
moves.forget()
assert(last:find("Thunderbolt") and mon.move1==15 and mon.pp1==14)
assert(mon.move2==45 and mon.pp2==28 and mon.ppUp2==2)
assert(mon.move3==10 and mon.pp3==33 and mon.ppUp3==1)
assert(mon.move4==0 and mon.pp4==0 and mon.ppUp4==0)
local tutor=moves.tutor("learnt",86,"Thunder Wave","Done.",moves.machine(86))
compatible=false
tutor()
assert(not Q.data.learnt and mon.move4==0)
compatible=true
tutor()
assert(Q.data.learnt and mon.move4==86 and mon.pp4==20)
tutor()
assert(last=="Done.")
choice=1
moves.forget()
assert(mon.move1==45 and mon.ppUp1==2)
mon.move2,mon.move3=0,0
moves.forget()
assert(mon.move1==45 and last:find("at least one"))
mon.isEgg=1
moves.forget()
assert(last:find("Come back"))
print("Move Deleter and tutor: PP Ups, HM, last move, stale ref, refusals and compatibility OK")
