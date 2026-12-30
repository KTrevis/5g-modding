local fields = {
    gotNugget = "boolean", beatBridgeRocket = "boolean",
    gotTM45 = "boolean", gotTM19 = "boolean",
    billStage = "string", gotSSTicket = "boolean",
}
for i = 1, 6 do fields["beatRoute24Trainer" .. i] = "boolean" end
for i = 1, 9 do fields["beatRoute25Trainer" .. i] = "boolean" end
return fields
