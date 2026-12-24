local fields = {
    northExplosion="boolean", northDance="boolean", northSlam="boolean",
    northHatched="boolean", northStickers="number", northGuest="boolean", northGuestInvited="boolean",
    northGuestResult="number",
    northDanced="boolean", northWins="number",
}
for _, prefix in ipairs({"m","n","s"}) do
    local first = prefix=="n" and 4 or 1
    local last = prefix=="m" and 3 or prefix=="n" and 10 or 13
    for i=first,last do
        if prefix~="s" or (i~=8 and i~=9) then fields["north-"..prefix..i]="boolean" end
    end
end
for i=1,12 do fields["northBall"..i]="boolean" end
return fields
