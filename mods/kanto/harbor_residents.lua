local keys = require("sevii_items")
local tradeGift = require("trade_gift")
-- Cerulean and Vermilion share the two halves of the Bike Voucher quest.
local Q, actors = require("mods.scenario-kit.quest"), require("actors")
local state, items = Q.data, require("items")
local function line(text)
    return function() Q.say(text) end
end
local function resident(zone, id, sprite, x, z, dir, talk)
    actors.place {zone=zone, id=id, sprite=sprite, x=x, z=z, dir=dir, talk=talk}
end
local function cry(species, text)
    return function()
        Mod.Game.PlayCry(species)
        Q.say(text)
    end
end

-- Red/Blue trades. Keep the requested Pokémon in the party until Trade succeeds.
local function exchange(key, wanted, request, species, offer, nickname, owner, trainerId, female)
    return function()
        if state[key] then return Q.say("How's " .. nickname .. "? My " .. request .. " is settling in nicely!") end
        if Q.ask("Would you trade your " .. request .. " for my " .. offer .. ", " .. nickname .. "?") ~= 1 then
            return Q.say("Maybe another time, then.")
        end
        local mon, why = Q.choosePokemon("Choose your " .. request .. ".", function(p)
            return p:Name() .. " Lv. " .. p.level
        end)
        if why == "empty" then return Q.say("Bring a " .. request .. " along next time!") end
        if not mon then return end
        if mon.isEgg == 1 or mon.species ~= wanted then return Q.say("I'm looking for a " .. request .. ".") end
        if not mon:Trade {wanted=wanted, species=species, trainer=owner, trainerId=trainerId,
            female=female, nickname=nickname} then
            return Q.say("The trade didn't go through. Check for a held item first.")
        end
        state[key] = true
        tradeGift(why, species)
        Q.say("You traded " .. request .. " for " .. nickname .. ", a " .. offer .. "!")
    end
end

local reactions = {"Slowbro took a snooze.", "Slowbro is loafing around.", "Slowbro turned away.", "Slowbro ignored orders."}
-- Reuse the trainer and officer sprites across town. Extra sprites made the last
-- two residents render as shadows while the rival and thief were both here.
local function slowbro()
    Mod.Game.PlayCry(80)
    Q.say(reactions[math.random(#reactions)])
end
resident(458, "cerulean-trainer", 11, 180, 85, 1, line("You're a Trainer too? Collecting, battling... It's a tough life!"))
resident(458, "cerulean-path", 8, 171, 85, 2, function()
    Q.say(state.gotSSTicket and "Slowbro finally moved! Turns out it just wanted to sit in the shade."
        or "I thought that Slowbro was going to cut down a bush. I've been waiting all morning.")
end)
resident(458, "cerulean-dex", 14, 155, 81, 3, line("You're writing an encyclopedia about Pokémon? Can I see the page for my favorite one?"))
resident(458, "cerulean-cyclist", 14, 155, 92, 3, line("I want a bright red Bicycle! I'll keep it indoors so it won't get dirty."))
local commands = {
    "Slowbro, use Sonic Boom! Come on, Slowbro, pay attention!",
    "Slowbro, punch! No, that's the wrong way!",
    "Slowbro, Withdraw! Oh, dear. It takes a skilled Trainer to get Pokémon to obey!",
}
local function coach() Q.say(commands[math.random(#commands)]) end
-- Reposition the pair on the next visit, once Bill has issued the ticket.
local function practice(id, sprite, x, dir, talk)
    actors.place {zone=458, id=id, sprite=sprite, x=x, z=93, dir=dir, talk=talk,
        when=function() return not state.gotSSTicket end}
    actors.place {zone=458, id=id .. "-shade", sprite=sprite, x=x, z=92, dir=dir, talk=talk,
        when=function() return state.gotSSTicket end}
end
practice("cerulean-slowbro", 4177, 175, 1, slowbro)
practice("cerulean-coach", 14, 176, 2, coach)
resident(465, "bike-shopper", 26, 9, 7, 2, line("A city bike suits me just fine. Where would I put my shopping basket on a mountain bike?"))
resident(465, "bike-admirer", 11, 5, 9, 2, function()
    Q.say((state.gotBicycle or Q.player:hasItem(items.bicycle)) and "Wow! Your Bicycle is really cool!"
        or "These bikes look great, but have you seen the prices?")
end)

local badges = {
    "Brock's Boulder Badge lets you use Flash to light up Rock Tunnel.",
    "Misty's Cascade Badge lets you use Cut on small trees.",
    "Lt. Surge's Thunder Badge lets you Fly back to towns you've visited.",
    "Erika's Rainbow Badge lets you use Strength to push boulders.",
    "Koga's Soul Badge lets you Surf across water.",
    "Sabrina awards the Marsh Badge at the Saffron Gym. Don't confuse it with the Fighting Dojo!",
    "Blaine awards the Volcano Badge. You'll need the Secret Key to enter his Gym on Cinnabar Island.",
    "The Earth Badge is the last check on Route 23. Bring all eight Badges to reach Victory Road!",
}
local names = require("region").badgeNames
local garden = Q.map(459)
actors.onTalk(garden:npc(0), function()
    while true do
        local i = Q.choose("Which Badge would you like to hear about?", names)
        if not badges[i] then return end
        Q.say(badges[i])
        if Q.ask("Would you like to hear about another Badge?") ~= 1 then return end
    end
end)
actors.onTalk(garden:npc(1), line("The back door leads to our little garden. It's a nice place to take a break."))
actors.onTalk(Q.map(460):npc(0), line("Go north across Nugget Bridge and follow the cape east. Bill lives right by the sea."))
actors.onTalk(Q.map(462):npc(0), line("My bike is still in the shop. The last time I took it out, I rode straight into a hedge!"))
-- A local newsletter connects the club in Pewter with the two workshops.
local oran = 155
resident(462, "berry-editor", 44, 5, 8, 3, function()
    if not state.berryBulletin then return Q.say("I edit the Berry Club bulletin. Ask about it at the Pewter Pokémon Center.") end
    if state.berryIssueClaimed then return Q.say("Take an Oran Berry to the miller in the east house. He makes medicine from the powder.") end
    if Q.ask("A reader! Quick quiz. Is a ripe Oran Berry blue?") ~= 1 then
        return Q.say("Have another look at the first issue. Look for a deep blue skin.")
    end
    if not Q.player:receiveItem(oran) then return Q.say("Your Bag is full. I'll save a sample for you.") end
    state.berryIssueClaimed = true
    Q.reward(oran, "Oran Berry", "Berries")
    Q.say("You got it! Show this sample to the miller in the east house.")
end)
actors.onTalk(Q.map(467):npc(0), function()
    -- The jar stays at the mill so no extra Key Item slot is needed.
    if state.berryPowder == nil then
        Q.say("I've set aside a jar for you here. I'll grind one Oran Berry into enough powder for a Potion.")
        state.berryPowder = 0
    end
    if state.berryPowder == 0 then
        if not Q.player:hasItem(oran) then return Q.say("Need a Berry? The editor in the west house has samples for Berry Club readers.") end
        if Q.ask("Grind one Oran Berry for your jar?") ~= 1 then return Q.say("Come back when your Berry is ripe.") end
        if not Q.player:handOverItem(oran) then return Q.say("I couldn't find that Berry in your Bag.") end
        state.berryPowder = 1
        Q.say("The millstones spin. Your jar fills with blue powder!")
    end
    if Q.ask("Trade the powder in your jar for a Potion?") ~= 1 then return Q.say("I'll keep your jar here.") end
    if not Q.player:receiveItem(items.potion) then return Q.say("Make some room in your Bag. Your powder is safe here.") end
    state.berryPowder = 0
    Q.reward(items.potion, "Potion", "Medicine")
end)
local tradeHouse = Q.map(466)
actors.onTalk(tradeHouse:npc(0), line("My husband loves trading Pokémon. If you're a collector, would you trade with him?"))
actors.onTalk(tradeHouse:npc(1), exchange("tradedLola", 61, "Poliwhirl", 124, "Jynx", "LOLA", "Don", 50466, false))

resident(545, "verm-water", 21, 125, 269, 2, line("We keep the harbor clean. Grimer multiply in toxic sludge!"))
resident(545, "verm-watcher", 69, 135, 272, 2, function()
    Q.say(state.shipLeft and "The S.S. Anne has sailed. She'll be back in about a year."
        or "Did you see the S.S. Anne moored in the harbor?")
end)
resident(545, "verm-builder", 28, 146, 269, 3, line("I'm putting up a building here. My Machop is tamping the ground flat."))
resident(545, "verm-machop", 4163, 149, 269, 1, cry(66, "Machop: Guoh! Gogogoh! Machop is stomping the ground flat."))
resident(545, "verm-sailor", 12571, 140, 280, 2, function()
    Q.say(state.shipLeft and "The S.S. Anne has left port. The ferry uses the east pier."
        or "The S.S. Anne is a luxury liner. We visit Vermilion once a year!")
end)
-- The town and the port share a field. A bridge leads south to the east
-- pier, where the sailor checks passes and walks the player aboard. The
-- purser asks for the destination on deck.
resident(545, "verm-ferry", 12571, 139, 273, 1, function()
    if not state.shipLeft then return Q.say("Welcome to the S.S. Anne! Have your ticket ready at the pier.") end
    if not state.seviiTrip then return Q.say("You'll need a Tri-Pass. Meet Bill on Cinnabar Island after beating Blaine.") end
    Q.say("The Sevii ferry boards at the east pier. Cross the bridge south of town, then turn east at the fork.")
end)
local gangway = require("mods.world-kit.world").warp {zone=828, x=23, z=4, dir=1,
    retry=require("scene_retry")(16)}
local function embark()
    local p = Q.player:position()
    if p and p.x ~= 164 then Q.player:walkTo(164, p.z) end
    -- The native gangway takes over on arrival and ends this scene.
    Q.player:walkTo(164, 326)
    return gangway()
end
actors.place {zone=650, id="verm-pier", sprite=12571, x=165, z=323, dir=2,
    when=function() return state.shipLeft end, talk=function()
    if not state.seviiTrip then return Q.say("You'll need a Tri-Pass. Meet Bill on Cinnabar Island after beating Blaine.") end
    if not keys.migrate() or not keys.hasPass() then return Q.say("Please bring your Tri-Pass or Rainbow Pass.") end
    if state.mysticTicket and not state.shownMystic and Q.player:hasItem(items.mysticTicket) then
        Q.say("A MysticTicket! We can take you to Navel Rock.")
        state.shownMystic = true
    end
    if state.auroraTicket and not state.shownAurora and Q.player:hasItem(items.auroraTicket) then
        Q.say("An AuroraTicket! We'll take you to Birth Island.")
        state.shownAurora = true
    end
    if Q.ask("The Sevii ferry is boarding. Show your pass and come aboard?") ~= 1 then
        return Q.say("We'll be here when you're ready.")
    end
    Q.say("Welcome aboard! The purser will announce the stops.")
    if not embark() then Q.say("The gangway is blocked. Let's try again in a moment.") end
end}
actors.place {zone=545, id="verm-aide", sprite=69, x=148, z=279, dir=2,
    when=function() return not state.spokeToPortAide end, talk=function(actor)
        Q.say(state.gotFlash and "Did Flash help you find your way through Rock Tunnel?"
            or "One of Professor Oak's aides is waiting on Route 2. Take Diglett's Cave to get there!")
        state.spokeToPortAide = true
        actor:Despawn()
    end}
resident(549, "verm-dux", 9, 5, 5, 1, exchange("tradedDux", 21, "Spearow", 83, "Farfetch'd", "DUX", "Lea", 50549, true))
resident(550, "verm-letter", 11, 7, 5, 2, line("I'm sending a letter to Saffron with my Pidgey. You can read it on the table."))
resident(550, "verm-pidgey", 4112, 4, 6, 3, cry(16, "Pidgey: Kurukkoo!"))
resident(550, "verm-post", 14, 9, 8, 2, line("Pidgey always flies north. I wonder who lives at the other end of that flight."))
local function letter()
    Q.say("Dear Pippi, I hope to see you soon. I heard Team Rocket is causing trouble in Saffron. Vermilion seems safe.")
end
Q.map(550):onInteract(5, 5, letter)
Q.map(550):onInteract(6, 5, letter)
resident(552, "verm-harbor", 67, 5, 6, 3, line("From my window I can see the pier. The crew ties up the ship before the first passenger steps ashore."))

-- Each boast changes the other fan's next line, including after a save.
resident(548, "fan-pikachu-owner", 20, 11, 8, 2, function()
    if state.pikachuBoast then
        state.pikachuBoast = false
        return Q.say("Humph! My Pikachu is twice as cute as that Seel!")
    end
    state.seelBoast = true
    Q.say("Isn't my Pikachu's tail adorable?")
end)
resident(548, "fan-seel-owner", 22, 3, 8, 3, function()
    if state.seelBoast then
        state.seelBoast = false
        return Q.say("Oh dear! My Seel is far more attractive than that Pikachu!")
    end
    state.pikachuBoast = true
    Q.say("I love my Seel! It squeals when I hug it!")
end)
resident(548, "fan-pikachu", 4121, 11, 9, 2, cry(25, "Pikachu: Chu! Pikachu!"))
resident(548, "fan-seel", 4183, 3, 9, 3, cry(86, "Seel: Kyuoo!"))
resident(548, "fan-reception", 80, 9, 4, 1, function()
    Q.say(state.leagueChampion and "Daisy in Pallet Town gave a grooming class here. Even the chairman sat still for once!"
        or "Our chairman loves to talk about his Pokémon. Make yourself comfortable!")
end)
