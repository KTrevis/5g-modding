-- Publish a complete, immutable view before the first menu frame. Drawing
-- and navigation never call back into a mod's Lua state.
local palette = {["."]="......", ["#"]="102858", s="2050A0", b="3878D8",
                 l="60A8F8", p="A8D8FF", w="D8F0FF"}
local registered = false
local styles = {title="T", muted="D", heading="H", accent="R", body="O"}

local function clean(text)
    return (text:gsub("[%z\31]", " "))
end

local function encode(header, tabs)
    if not tabs then return "" end
    assert(#tabs == 1 or #tabs == 2, "expected one or two pause tabs")
    local view = {header, clean(tabs[1].label), tabs[2] and clean(tabs[2].label) or "",
                  clean(tabs[1].empty or ""), tabs[2] and clean(tabs[2].empty or "") or ""}
    for i, tab in ipairs(tabs) do
        assert(tab.label ~= "", "missing tab label")
        for _, row in ipairs(tab.rows) do
            local blocks = {}
            for _, block in ipairs(row.detail or {}) do
                if block.icon then
                    local id = block.icon == "pokedex" and 0 or block.icon
                    assert(math.type(id) == "integer" and id >= 0 and id <= 65535, "invalid icon")
                    blocks[#blocks+1] = "I" .. id
                elseif block.text and block.text ~= "" then
                    local style = assert(styles[block.style or "body"], "invalid block style")
                    blocks[#blocks+1] = style .. clean(block.text)
                end
            end
            local color = row.color or "FFFFFF"
            assert(color:match("^%x%x%x%x%x%x$"), "expected RRGGBB")
            view[#view+1] = tostring(i)
            view[#view+1] = clean(row.subtitle or "")
            view[#view+1] = color
            view[#view+1] = clean(row.title)
            view[#view+1] = table.concat(blocks, "\31")
        end
    end
    return table.concat(view, "\0") .. "\0"
end

local function register(spec)
    assert(not registered, "only one pause entry per mod")
    assert(type(spec.build) == "function" and #spec.label > 0 and #spec.label < 40)
    assert(not spec.shortcut or spec.shortcut == "Y", "unsupported pause shortcut")
    local icon = spec.icon or string.rep(".", 22*24)
    assert(#icon == 22*24, "invalid pause icon")
    local colors = spec.palette or palette
    icon = icon:gsub(".", function(pixel)
        if pixel == "." then return "......" end
        local color = colors[pixel]
        assert(color and color:match("^%x%x%x%x%x%x$"), "invalid pause pixel")
        return color
    end)
    local header = table.concat({clean(spec.label), clean(spec.title or spec.label),
                                 icon, spec.shortcut or ""}, "\0")
    Mod.OnPauseBuild(function()
        return encode(header, spec.build())
    end)
    registered = true
end

local pause = {register=register}
return pause --[[@as PausePages]]
