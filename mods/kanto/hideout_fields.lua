local fields = {
    hideoutOpen = "boolean", liftKeyDropped = "boolean", gotLiftKey = "boolean",
    beatHideoutBoss = "boolean", gotSilphScope = "boolean",
}
for i = 1, 12 do fields["hideoutRocket" .. i] = "boolean" end
return fields
