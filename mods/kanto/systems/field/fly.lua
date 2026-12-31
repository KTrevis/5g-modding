local install = require("mods.regions.fly")
local moves = require("systems.field.field_moves")
local region = require("campaign.region")
install({region}, moves)
