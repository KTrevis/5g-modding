local fields = {
    foamEast = "number", foamWest = "number",
    foamDeepEast = "boolean", foamDeepWest = "boolean",
    beatArticuno = "boolean",
}
for i = 1, 20 do fields["foamTrainer" .. i] = "boolean" end
return fields
