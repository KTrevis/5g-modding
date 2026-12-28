-- moltresDefeated is only read from older saves. A knockout no longer removes Moltres.
local fields = {taughtDoubleEdge = "boolean", moltresDefeated = "boolean", beatMoltres = "boolean", victoryDrop = "boolean"}
for i = 1, 4 do fields["victoryPlate"..i] = "boolean" end
for i = 1, 8 do fields["victoryItem"..i] = "boolean" end
for i = 1, 11 do fields["victoryTrainer"..i] = "boolean" end
return fields
