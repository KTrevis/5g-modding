local fields = {
    towerMode="number", towerWins="number", towerStart="number",
    towerResult="number", towerTime="number", towerInterrupted="boolean",
    towerElapsedCs="number", towerTimeCs="number",
}
for i=1,4 do
    fields["towerBest"..i]="number"
    fields["towerBestCs"..i]="number"
    fields["towerAward"..i]="boolean"
    fields["towerCandy"..i]="boolean"
end
return fields
