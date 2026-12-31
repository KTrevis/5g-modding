local fields = {
    beatKarateMaster = "boolean", dojoGift = "number",
    gotTM29 = "boolean", gotTM31 = "boolean",
}
for i = 1, 4 do fields["beatDojo" .. i] = "boolean" end
return fields
