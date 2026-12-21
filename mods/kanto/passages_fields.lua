local fields = {
    gaveSaffronDrink = "boolean", tradedSpot = "boolean",
    tunnelFullRestore = "boolean", tunnelXSpecial = "boolean",
}
for i = 1, 6 do fields["beatRoute6Trainer" .. i] = "boolean" end
return fields
