local fields = {
    plantHeal = "boolean", plantStone = "boolean", plantCandy = "boolean",
    plantElixir = "boolean", plantRope = "boolean", plantZapdos = "boolean",
}
for i = 1, 8 do fields["plantBall" .. i] = "boolean" end
return fields
