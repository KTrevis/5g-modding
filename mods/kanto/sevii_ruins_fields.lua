local fields = {heracrossRecord="number", tanobyStones="number", tanobyLayout="string"}
for i=1,12 do fields["patternTrainer"..i] = "boolean" end
return fields
