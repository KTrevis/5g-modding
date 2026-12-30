local fields = {beatBlaine = "boolean", gotTM38 = "boolean", beatCinnabarTrainer0 = "boolean"}
for i = 1, 6 do
    fields["cinnabarGate" .. i] = "boolean"
    fields["beatCinnabarTrainer" .. i] = "boolean"
end
return fields
