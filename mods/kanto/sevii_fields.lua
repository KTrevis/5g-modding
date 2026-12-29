local fields = {
    suicuneStage = "number",
    seviiBagReady = "boolean", seviiGideonWon = "boolean",
    shownMystic = "boolean", shownAurora = "boolean",
    mysticTicket = "boolean", auroraTicket = "boolean",
    seviiEgg = "boolean", seviiEggReserved = "boolean", seviiSmash = "boolean",
    seviiSailing = "number", seviiTrip = "number", seviiNetwork = "number", seviiArrival = "boolean",
    seviiInvited = "boolean", seviiFarewell = "boolean", seviiMap = "boolean",
    seviiPassword1 = "boolean", seviiRivalSix = "boolean", seviiLinkedNow = "boolean",
    -- Keep records from earlier saves separate from the new campaign.
    seviiRescue = "number",
    seviiStage = "number",
    seviiHot = "boolean", seviiCold = "boolean", seviiLabPrize = "boolean",
    seviiTowerLow = "boolean", seviiTowerHigh = "boolean", seviiTowerPrize = "boolean",
    seviiComplete = "boolean",
    seviiPrintEast = "boolean",
    seviiPrintWest = "boolean",
    seviiPrintPrize = "boolean",
}
for key,kind in pairs(require("mods.adventure.roamers").fields("roamer",3)) do fields[key]=kind end
return fields
