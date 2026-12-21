local fields = {
    cutRoute9 = "boolean", route9Teleport = "boolean", route9Ether = "boolean",
    route10SuperPotion = "boolean", route10MaxEther = "boolean",
}
for i = 1, 9 do fields["beatRoute9Trainer" .. i] = "boolean" end
for i = 1, 6 do fields["beatRoute10Trainer" .. i] = "boolean" end
return fields
