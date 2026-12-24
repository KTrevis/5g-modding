local fields = {
    towerMode="number", towerWins="number", towerStart="number",
    towerResult="number", towerTime="number", towerInterrupted="boolean",
}
for i=1,4 do
    fields["towerBest"..i]="number"
    fields["towerAward"..i]="boolean"
end
return fields
