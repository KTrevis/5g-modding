-- IDs stay independent of trainer order on the map.
local fields = {
    squareMaxRevive = "boolean", squareMonday = "number", squareStone = "boolean", squareReflection = "boolean",
    taughtMegaPunch = "boolean", taughtMegaKick = "boolean",
    boughtMagikarp = "boolean", beatMoonScientist = "boolean", moonFossil = "string",
    moonRoute4 = "boolean", moonWhirlwind = "boolean", moonWaterGun = "boolean",
    moonMegaPunch = "boolean", moonHpUp = "boolean", moonStone = "boolean",
    moonPotion1 = "boolean", moonPotion2 = "boolean", moonCandy = "boolean", moonRope = "boolean",
}
for i = 1, 8 do fields["moonRoute3_" .. i] = "boolean" end
for i = 1, 7 do fields["moonGround" .. i] = "boolean" end
for i = 1, 4 do fields["moonRocket" .. i] = "boolean" end
return fields
