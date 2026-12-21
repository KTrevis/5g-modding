local Q, G = Mod.Quest(), Mod.Game

require("actors").place {
    zone = 765, id = "mewtwo", sprite = 4247, x = 19, z = 17, dir = 1,
    when = function() return Q.data.leagueChampion and not Q.data.beatMewtwo end,
    talk = function(actor)
        if Q.ask("The water is perfectly still. A voice echoes in your head. Face Mewtwo?") ~= 1 then return end
        local result = Q.wildBattle(150, 70)
        if result == G.OUTCOME_WIN or result == G.OUTCOME_CAUGHT or result == G.OUTCOME_FLED then
            Q.data.beatMewtwo = true
            actor:Despawn()
        end
    end,
}
