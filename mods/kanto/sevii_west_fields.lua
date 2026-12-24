-- Inventory changes are persisted by pickup, including the four hidden tiles.
local fields={westShop="number"}
for _,id in ipairs({"amara","maria","abigail","finn","garrett","tommy","sharon","tanya","shea","hugh","bryce","claire","mik",
        "nikki","violet","amira","alexis","tisha","joy"}) do
    fields["west-"..id]="boolean"
end
for _,key in ipairs({"westEther","westRepel","westCarbos","westZinc","westRevive","westMaxEther","westHeal","westMaxElixir"}) do
    fields[key]="boolean"
end
return fields
