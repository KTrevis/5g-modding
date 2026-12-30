local fields = {
    islandFossil = "number", islandReady = "boolean", islandTM35 = "boolean",
    islandDoris = "boolean", islandCrinkles = "boolean", islandSailor = "boolean",
}
for i = 1, 9 do fields["beatRoute21Trainer" .. i] = "boolean" end
return fields
