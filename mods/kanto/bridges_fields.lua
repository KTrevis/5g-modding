local fields = {
    gotSuperRod = "boolean", magikarpRecord = "number", gotTM39 = "boolean", gotExpShare = "boolean",
    gotTM16 = "boolean", route12Iron = "boolean", gotTM20 = "boolean",
    route12Potion = "boolean", route13PPUp = "boolean", route13Calcium = "boolean",
    cutRoute12Iron = "boolean", cutRoute12Grass = "boolean", cutRoute15 = "boolean", cutRoute15North = "boolean",
}
for route = 12, 15 do
    for i = 1, route == 12 and 7 or 10 do fields["beatRoute" .. route .. "Trainer" .. i] = "boolean" end
end
return fields
