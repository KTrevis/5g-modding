local fields = {
    cutRoute8West = "boolean", cutRoute8East = "boolean",
    westTunnelNugget = "boolean", westTunnelElixir = "boolean",
}
for i = 1, 9 do fields["beatRoute8Trainer" .. i] = "boolean" end
return fields
