local fields = {
    taughtThunderWave = "boolean",
    gotCardKey = "boolean", gotTM36 = "boolean", silphElixir = "boolean", silphMaxPotion = "boolean",
}
for i = 1, 20 do fields["silphDoor" .. i] = "boolean" end
for i = 1, 30 do fields["silphTrainer" .. i] = "boolean" end
for i = 1, 14 do
    if i ~= 7 then fields["silphItem" .. i] = "boolean" end
end
return fields
