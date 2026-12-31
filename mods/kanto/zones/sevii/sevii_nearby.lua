-- These islands share a single field across several routes. Only bind
-- actors in the local window. Keep existing handles while they stay in it.
local Q = require("mods.scenario-kit.quest")
local placement = require("mods.actors.placement")
local radius = require("zones.sevii.sevii_radius")
local windows = {}

local function window(zone)
    local list, pending = {}, {}
    local function visible(entry, p)
        return math.abs(entry.x-p.x)<=radius[zone] and math.abs(entry.z-p.z)<=radius[zone]
    end
    placement.onEnter(zone, function()
        local p=Q.player:position()
        if not p then return false end
        pending={}
        for _,entry in ipairs(list) do entry.visible=visible(entry,p) end
    end)
    local function apply()
        -- Release slots first, including on retries after a busy frame.
        for _,show in ipairs({false,true}) do
            for entry in pairs(pending) do
                if entry.visible==show and entry.refresh()~=false then pending[entry]=nil end
            end
            for entry in pairs(pending) do if not entry.visible then return end end
        end
    end
    local map=Q.map(zone)
    map:onStep(function(p)
        for _,entry in ipairs(list) do
            local show=visible(entry,p)
            if show~=entry.visible then entry.visible=show pending[entry]=true end
        end
        if next(pending) then apply() end
    end)
    map:onIdle(function() if next(pending) then apply() end end)
    windows[zone]=list
    return list
end

return function(spec,fixed)
    if not radius[spec.zone] then return placement.place(spec,fixed) end
    local list=windows[spec.zone] or window(spec.zone)
    local entry={x=spec.x,z=spec.z}
    local when=spec.when
    spec.when=function() return entry.visible and (not when or when()) end
    entry.refresh=placement.place(spec,fixed)
    list[#list+1]=entry
    return entry.refresh
end
