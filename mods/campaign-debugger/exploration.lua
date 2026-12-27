-- Walk anywhere without a battle. The switch belongs to this campaign VM:
-- nothing is saved, and a restart or a reload turns it off.
local function build(S)
    S.exploring = false
    -- Returning true refuses the event: no wild Pokemon, no trainer in sight.
    Mod.On("encounter.wild", function()
        if S.exploring or S.skipWild then return true end
    end)
    Mod.On("trainer.spotted", function() if S.exploring then return true end end)
    return function(args)
        local value = args[1]
        assert(#args <= 1 and (value == nil or value == "on" or value == "off"), "explore [on | off]")
        if value then S.exploring = value == "on" end
        return {exploring = S.exploring}
    end
end

return build --[[@as BuildExploration]]
