local fields = {
    foughtShipRed = "boolean", challengedShipBlue = "boolean", spokeShipBlue = "boolean",
    beatShipRival = "boolean", helpedCaptain = "boolean",
    gotHM01 = "boolean", shipLeft = "boolean",
}
for i = 1, 16 do fields["shipTrainer" .. i] = "boolean" end
return fields
