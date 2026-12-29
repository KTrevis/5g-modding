local Q = require("mods.scenario-kit.quest")
local actors, items, rocket = require("actors"), require("items"), require("rocket")
local Shop = require("mods.shop-kit.shop")(Q)

local function resident(zone, id, sprite, x, z, dir, dialogue, when)
    actors.place {zone=zone, id="celadon-" .. id, sprite=sprite, x=x, z=z, dir=dir, when=when,
        talk=type(dialogue) == "function" and dialogue or function() Q.say(dialogue) end}
end

-- Kanto already uses all 27 extra machine slots. Use FireRed's tutor and
-- the two compatible Kanto species from Red's TM41 list.
local softboiled = require("move_specialists").tutor("taughtSoftboiled", 135, "Soft-Boiled",
    "Soft-Boiled restores half of the user's maximum HP. A little rest goes a long way!",
    function(mon) return mon.species == 113 or mon.species == 151 end)

resident(575, "koffing", 154, 78, 198, 3, "I caught a Koffing on Cinnabar Island. He's sweet, but when he's angry, he breathes poison!")
resident(575, "gym-fan", 28, 79, 211, 0, "I came to watch a Gym battle. I stayed to see the flowers bloom!")
resident(575, "reputation", 21, 88, 201, 2, "All those flowers, and people only know our city for the Game Corner!")
resident(575, "lost-coins", 28, 98, 205, 0, "I should've traded my coins for a prize. Now I haven't got a single one left!")
resident(575, "softboiled", 69, 96, 204, 0, softboiled)
resident(575, "fisher", 12574, 109, 194, 2, "Meet my partner, Poliwrath! One Water Stone was all it took for my Poliwhirl to evolve.")
resident(575, "poliwrath", 4159, 107, 194, 3, "Poliwrath: Ribbit! Ribbit!")
-- FireRed removes the two grunts and the Silph employee after Giovanni leaves.
local function occupied() return not Q.data.beatHideoutBoss end
resident(575, "grunt-south", rocket.male[1], 106, 211, 2, "What are you staring at?", occupied)
resident(575, "grunt-east", rocket.male[1], 117, 194, 2, "Keep out of Team Rocket's way!", occupied)
resident(575, "tea", 14, 99, 193, 0, "I burned my tongue on some hot tea! Next time I'll let it cool first.")
resident(575, "scientist", 73, 112, 201, 2, "Someone stole the Silph Scope from our lab! It can reveal the identity of a ghost.", occupied)

-- The restaurant's first native customer gives the Coin Case in celadon.lua.
actors.onTalk(Q.map(597):npc(1), function() Q.say("My Pokémon get tired so quickly. I'm always running up to the drugstore on 5F.") end)
resident(597, "cook", 66, 6, 4, 3, "The kitchen's closed for a little while. Even cooks need a lunch break!")
resident(597, "basement", 24, 4, 5, 3, "Psst! Did you know there's a basement under the Game Corner?")
resident(597, "diner", 63, 10, 5, 1, "Munch... That fellow at the next table lost everything at the slots.")
actors.onTalk(Q.map(598):npc(0), function() Q.say("Whatever you do, don't touch the Game Corner poster! There's definitely no secret switch behind it!") end)
resident(598, "chief", 44, 5, 6, 3, "Hear that jingling? Those slot machines are making us a fortune!")
resident(598, "shipment", rocket.male[1], 6, 5, 2, "Chief! We just shipped two thousand Pokémon to the Prize Exchange!")
resident(599, "hotel-desk", 29, 6, 6, 1, "Pokémon? This hotel is for people. And we're full tonight!")
resident(599, "tourist", 17, 10, 7, 2, "I'm here with my brother and my boyfriend. Isn't Celadon pretty?")
resident(599, "boyfriend", 19, 12, 7, 2, "I thought it was just the two of us. Why did she bring her brother?")
resident(599, "brother", 8, 12, 4, 2, "My sister promised we'd go to the game shop. It's on 3F!")

resident(595, "manager", 29, 7, 12, 2, function()
    if Q.data.leagueChampion then return Q.say("Daisy taught me to brush Meowth gently behind the ears. Now he never wants me to stop!") end
    if Q.data.gaveSaffronDrink or Q.data.teaFlask then return Q.say("The guards at the gates share everything, even their tea.") end
    if Q.ask("Taking the road to Saffron? Could you deliver this tea to the guards?") ~= 1 then return end
    Q.data.teaFlask = true
    Q.say("You tucked a flask of tea into your pack. Take it to any Saffron gate.")
end)
resident(595, "meowth", 4149, 4, 11, 3, "Meowth: Meow!")
resident(595, "clefairy", 4132, 4, 15, 3, "Clefairy: Pi pippippi!")
resident(595, "nidoran", 4126, 8, 10, 2, "Nidoran: Kya kyaoo!")
resident(593, "programmer", 73, 7, 10, 1, "I'm the programmer! See that little fellow walking across the screen? I taught him to do that.")
resident(593, "artist", 28, 7, 13, 0, "I'm the graphic artist. Hold still... Yes, I drew you!")
resident(593, "writer", 25, 13, 12, 0, "I wrote the story. My favorite Gym Leader? Erika! Or Misty. Wait, I forgot about Sabrina!")
resident(591, "hiker", 64, 9, 7, 2, "I know everything about Pokémon! Want to finish your Pokédex? Try trading with friends.")

local function clerk(zone, id, x, z, offers)
    resident(zone, id, 77, x, z, 1, Shop.counter {
        prompt="What would you like?", offers=offers, success="Thank you! Come again!",
        funds="You don't have enough money.", failed="Check the space in your Bag.",
    })
end

resident(582, "receptionist", 80, 8, 14, 1, "Welcome to Celadon Department Store! Trainer supplies on 2F, games on 3F, gifts on 4F, vitamins on 5F and drinks on the roof!")
clerk(581, "supplies", 6, 8, {
    {item=3, label="Great Ball", price=600}, {item=26, label="Super Potion", price=700},
    {item=28, label="Revive", price=1500}, {item=76, label="Super Repel", price=500},
    {item=18, label="Antidote", price=100}, {item=19, label="Burn Heal", price=250},
    {item=20, label="Ice Heal", price=250}, {item=21, label="Awakening", price=250},
    {item=22, label="Paralyze Heal", price=200},
})
clerk(581, "machines", 12, 8, {
    {item=items.tm32, label="Double Team", price=1000}, {item=360, label="Reflect", price=1000},
    {item=items.tm37, label="Egg Bomb", price=2000}, {item=items.tm01, label="Mega Punch", price=3000},
    {item=664, label="Mega Kick", price=3000}, {item=items.tm09, label="Take Down", price=3000},
    {item=663, label="Submission", price=3000},
})
resident(581, "repel", 25, 6, 12, 2, "Super Repel keeps weaker Pokémon away for longer than an ordinary Repel.")
resident(581, "revive", 15, 7, 15, 0, "Going on a long trip? Pick up a few Revives before you go.")
resident(580, "trainer-id", 9, 5, 11, 3, "Check a Pokémon's summary to find its original Trainer's name and ID number.")
resident(580, "kangaskhan", 12, 5, 8, 3, "My friend's trading me a Kangaskhan for my Graveler!")
resident(580, "graveler", 13, 7, 8, 2, "I collect Graveler. Wait... The one I just got turned into a Golem!")
resident(580, "trade-id", 11, 8, 15, 0, "Different Trainer ID? That Pokémon came from a trade!")
clerk(579, "gifts", 10, 8, {
    {item=items.pokeDoll, label="Poké Doll", price=1000}, {item=82, label="Fire Stone", price=2100},
    {item=83, label="Thunder Stone", price=2100}, {item=84, label="Water Stone", price=2100},
    {item=85, label="Leaf Stone", price=2100}, {item=items.linkCable, label="Link Cable", price=2100},
    {item=140, label="Thanks Mail", price=50},
})
resident(579, "boyfriend-gift", 19, 5, 10, 3, "I came to buy my girlfriend a Poké Doll. Now I want one too!")
resident(579, "doll", 11, 11, 12, 0, "If a wild Pokémon corners you, toss a Poké Doll to distract it and get away!")
clerk(578, "battle", 6, 8, {
    {item=60, label="X Accuracy", price=950}, {item=55, label="Guard Spec.", price=700},
    {item=56, label="Dire Hit", price=650}, {item=57, label="X Attack", price=500},
    {item=58, label="X Defend", price=550}, {item=59, label="X Speed", price=350},
    {item=61, label="X Special", price=350},
})
clerk(578, "vitamins", 12, 8, {
    {item=45, label="HP Up", price=9800}, {item=46, label="Protein", price=9800},
    {item=47, label="Iron", price=9800}, {item=48, label="Carbos", price=9800},
    {item=49, label="Calcium", price=9800}, {item=52, label="Zinc", price=9800},
})
resident(578, "calcium", 44, 5, 12, 1, "Calcium helps Special Attack. For Speed, try Carbos.")
resident(578, "protein", 68, 11, 13, 3, "Protein for Attack, Iron for Defense. I keep mixing them up!")
resident(577, "brother-roof", 18, 13, 9, 0, "My little sister's a Trainer. You'd never guess it from the fuss she makes over a drink!")
