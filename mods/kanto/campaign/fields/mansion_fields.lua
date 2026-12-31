local fields = {mansionSwitch = "boolean", mansionLatch = "boolean", gotSecretKey = "boolean"}
fields.foughtRedMansion = "boolean"
for i = 1, 12 do fields["mansionItem" .. i] = "boolean" end
for i = 1, 6 do fields["mansionTrainer" .. i] = "boolean" end
return fields
