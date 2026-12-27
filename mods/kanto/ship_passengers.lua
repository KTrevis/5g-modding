-- The cabins use Kenon's numbering. Leave the rival's escape path and
-- the trainers' two-tile sight lines clear.
local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local heal = require("heal_party")
local function passenger(zone, id, sprite, x, z, dir, dialogue)
    actors.place {zone=zone, id="ship-" .. id, sprite=sprite, x=x, z=z, dir=dir,
        talk=type(dialogue) == "function" and dialogue or function() Q.say(dialogue) end}
end

passenger(651, "waiter", 42, 17, 10, 3, "Bonjour! I'm your waiter. What will you have? Ah, the strong, silent type!")
passenger(651, "sailor", 67, 25, 10, 2, "The passengers are restless. Some of them might challenge you to a battle!")
passenger(654, "tourist", 24, 6, 5, 2, "A cruise is so elegant, yet so cozy!")
passenger(654, "child", 9, 3, 5, 1, "I always travel with Wigglytuff!")
passenger(654, "wigglytuff", 4137, 3, 7, 3, function()
    Mod.Game.PlayCry(40)
    Q.say("Wigglytuff: Puup pupuu!")
end)
passenger(655, "pie", 15, 6, 6, 2, function()
    if Q.ask("Oh, are you taking dessert orders?") == 1 then
        local order = Mod.Game.GetPlayer().sex == 1 and "Miss, one slice of cherry pie!" or "Sir, one slice of cherry pie!"
        Q.say(order .. " Wait, is that a Poké Ball? I thought you were holding a little tray!")
    else
        Q.say("Another passenger! If you find the dessert cart, save me a slice of cherry pie.")
    end
end)
passenger(656, "family", 26, 3, 7, 0, "We're sailing around the world. My children want to battle in every port!")
passenger(657, "rest", 51, 6, 5, 2, function()
    if Q.ask("It's a long voyage. Would you and your Pokémon like to rest here?") ~= 1 then
        return Q.say("Come back whenever you need a break.")
    end
    heal()
    Q.say("All rested! Enjoy the rest of the cruise.")
end)
passenger(658, "agent", 83, 3, 6, 3, "Shh! I'm a Global Police agent. I'm on the trail of Team Rocket!")

passenger(659, "cook-rush", 66, 4, 7, 3, "Out of the way, mon petit! The dinner rush is on!")
passenger(659, "cook-ball", 65, 7, 9, 2, "Someone threw a strange ball in with the scraps.")
passenger(659, "cook-dizzy", 66, 8, 6, 3, "I'm so busy I'm getting dizzy. Or is that the ship?")
passenger(659, "cook-spuds", 65, 11, 7, 2, "Hum-de-hum... I peel spuds every day! Hum-hum...")
passenger(659, "cook-snorlax", 66, 12, 10, 3, "Have you heard of Snorlax? All it does is eat and sleep!")
passenger(659, "cook-onions", 65, 15, 9, 2, "Sniff... They always give me the onions... Sniff...")
local dishes = {
    "Salmon du Salad! The guests may complain it's fish again.",
    "Eels au Barbecue! I fear the guests will mutiny!",
    "Prime Beef Steak! Now, do I have enough fillets?",
}
passenger(659, "chef", 66, 11, 4, 1, function()
    Q.say("I am le chef! Tonight's main course is " .. dishes[math.random(#dishes)])
end)

passenger(661, "cargo", 19, 3, 6, 3, "My buddy Machoke is strong enough to push huge boulders!")
passenger(661, "machoke", 4164, 6, 6, 2, function()
    Mod.Game.PlayCry(67)
    Q.say("Machoke: Gwoh! Goggoh!")
end)
passenger(666, "steward", 42, 11, 15, 3, "At every port we hold a party for invited Trainers aboard this luxury liner.")
passenger(667, "snorlax", 44, 3, 6, 3, function()
    Q.say("In all my travels I've never seen a Pokémon sleep so soundly. It looked like this!")
    Q.dexPage(143)
    if Mod.Game.DexSighting then Mod.Game.DexSighting(143) end
end)
passenger(669, "surf", 44, 3, 6, 3, "I've seen Pokémon ferry people across the water on their backs.")
passenger(669, "cut", 69, 6, 6, 2, "With HM01, a Pokémon that can learn Cut can clear small trees from your path.")
passenger(671, "father", 24, 3, 6, 3, "Have you visited the Safari Zone in Fuchsia City? I saw so many rare Pokémon!")
passenger(671, "son", 8, 6, 6, 2, "Dad and I love the Safari Zone!")
passenger(672, "captain-hint", 15, 3, 6, 3, "The captain looked so pale when he went upstairs. I hope he's all right.")
passenger(672, "seasick", 21, 6, 6, 2, "I hear even experienced sailors get seasick.")
passenger(674, "swordsman", 67, 11, 5, 1, "Our captain is a master swordsman. He even teaches Cut to Pokémon!")
passenger(675, "party", 19, 11, 6, 1, "The party's over. We'll be leaving port soon.")
passenger(675, "scrub", 67, 5, 10, 3, "Scrubbing the deck is hard work!")
passenger(675, "air", 18, 12, 12, 0, "Urf... I came out here for some fresh air.")
