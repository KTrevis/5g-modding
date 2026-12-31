local fields = {
    towerRope = "boolean", towerElixir = "boolean", towerAwakening = "boolean",
    towerHpUp = "boolean", towerNugget = "boolean", towerCandy = "boolean",
    towerAccuracy = "boolean", towerHiddenElixir = "boolean",
}
for i = 1, 13 do fields["beatChanneler" .. i] = "boolean" end
return fields
