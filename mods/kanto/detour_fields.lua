local fields = {
    gotFlash = "boolean", gotItemfinder = "boolean", clearedRoute2Door = "boolean",
    clearedRoute12Snorlax = "boolean", tradedMarcel = "boolean", tradedTerry = "boolean",
    route11Rope = "boolean", route2HpUp = "boolean", route2MoonStone = "boolean",
}
for i = 1, 10 do fields["beatRoute11Trainer" .. i] = "boolean" end
return fields
