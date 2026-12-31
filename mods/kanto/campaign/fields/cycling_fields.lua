local fields = {
    cutRoute16 = "boolean", gotHM02 = "boolean", tradedMarc = "boolean",
    cyclingCandy = "boolean", cyclingRestore = "boolean", cyclingPPUp = "boolean",
    cyclingRevive = "boolean", cyclingElixir = "boolean",
}
for i = 1, 19 do fields["beatCyclist" .. i] = "boolean" end
return fields
