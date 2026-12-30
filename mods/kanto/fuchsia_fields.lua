local fields = {
    taughtSubstitute = "boolean",
    clearedRoute16Snorlax = "boolean", gotGoodRod = "boolean",
    beatKoga = "boolean", gotTM06 = "boolean",
}
for i = 1, 6 do fields["beatFuchsiaTrainer" .. i] = "boolean" end
return fields
