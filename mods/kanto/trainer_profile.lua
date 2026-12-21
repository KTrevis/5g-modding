-- Noir reads AI and prize money from the native record.
-- Defaults follow the common single-battle values for the class in Black.
local G = Mod.Game
local profiles = {}
local defaults = {
    [2]={1,4}, [3]={0,4}, [4]={5,5}, [5]={5,5}, [8]={1,10}, [9]={1,10},
    [17]={5,12}, [18]={5,12}, [24]={7,15}, [25]={7,15}, [26]={1,10}, [27]={1,6}, [28]={1,6},
    [29]={1,8}, [30]={1,8}, [31]={1,8}, [32]={1,8}, [33]={1,12},
    [35]={5,8}, [36]={5,8}, [39]={1,10}, [42]={1,40}, [44]={1,10}, [46]={5,12}, [49]={7,15},
    [50]={7,15}, [51]={3,8}, [52]={5,12}, [57]={1,6}, [64]={3,8},
    [65]={1,8}, [72]={1,8}, [74]={1,8}, [76]={1,50}, [77]={1,10},
    [84]={1,4}, [85]={1,4},
}
local fallback = {1,8}

return function(spec, name, class, party)
    local key = spec.id
    if not profiles[key] then
        local rules = defaults[class] or fallback
        local text = spec.defeat or spec.after or "You got the better of me!"
        local row = G.DefineTrainer(name, class, party, text,
            spec.ai or rules[1], spec.moneyRate or rules[2])
        assert(row, "Cannot register trainer " .. key)
        profiles[key] = row
    end
    return profiles[key]
end
