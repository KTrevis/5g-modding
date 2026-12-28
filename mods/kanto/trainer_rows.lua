-- Keys identify the old battle profiles, never the ID passed to the game.
-- Copy the source slots (including difficulty and held items) before the
-- scene supplies its team. Speech keys are the game's in-battle triggers.
local profiles = {
    [1] = {source = 1, slots = {1}, lines = {
        [1] = "Hey! I wanted to win that one!",
    }},
    [11] = {source = 11, slots = {1, 2}, lines = {
        [17] = "That's a solid hit!",
        [19] = "Stand firm! We can take it!",
        [1] = "You broke through my defense!",
    }},
    [12] = {source = 12, slots = {1, 2}, lines = {
        [17] = "Hey! Watch the splash!",
        [19] = "Time to turn the tide!",
        [1] = "You swept me away!",
    }},
    [13] = {source = 24, slots = {1, 2, 3, 3}, lines = {
        [17] = "So that's your strategy.",
        [19] = "I still have one last move.",
        [1] = "How could I lose to a kid?",
    }},
    [21] = {source = 21, slots = {1, 2, 1, 2}, lines = {
        [17] = "You saw through that trick.",
        [19] = "One last trick up my sleeve!",
        [1] = "A fine display of skill!",
    }},
    [22] = {source = 22, slots = {1, 2, 3}, lines = {
        [17] = "Now we're getting charged up!",
        [19] = "Give it everything you've got!",
        [1] = "You blew a fuse in my plans!",
    }},
    [23] = {source = 23, slots = {1, 2, 3}, lines = {
        [17] = "What a clever move!",
        [19] = "We can still bloom!",
        [1] = "That was a lovely battle.",
    }},
    [24] = {source = 24, slots = {1, 2, 3}, lines = {
        [17] = "You have some nerve!",
        [19] = "Let's settle this here!",
        [1] = "I underestimated you.",
    }},
    [25] = {source = 25, slots = {1, 2, 3, 3}, lines = {
        [17] = "I sensed that move.",
        [19] = "The outcome is still unclear.",
        [1] = "I didn't foresee this defeat.",
    }},
    [26] = {source = 26, slots = {1}, lines = {
        [1] = "You got me!",
    }},
    [33] = {source = 33, slots = {1, 2}, lines = {
        [1] = "I thought I had you!",
    }},
    [34] = {source = 34, slots = {1, 2, 3}, lines = {
        [1] = "You really know how to battle!",
    }},
    [42] = {source = 42, slots = {1, 2, 3, 4}, lines = {
        [1] = "You got past my whole team!",
    }},
    [53] = {source = 53, slots = {1}, lines = {
        [17] = "Let's see what you can do!",
        [20] = "I'm still in this!",
        [1] = "What? I picked the wrong one?",
    }},
    [90] = {source = 90, slots = {1, 2, 3, 4}, lines = {
        [17] = "Where did you learn that move?",
        [20] = "Don't get cocky!",
        [1] = "You beat me again?",
    }},
    [91] = {source = 91, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = "I know that trick!",
        [20] = "I can still turn this around!",
        [1] = "How do you keep doing that?",
    }},
    [131] = {source = 25, slots = {1, 2, 3, 3}, intro = 54, lines = {
        [17] = "Now that's a fiery attack!",
        [19] = "Turn up the heat!",
        [1] = "My fire went out!",
    }},
    [228] = {source = 228, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = "That move sent a chill through me!",
        [19] = "Let's put this battle on ice!",
        [20] = "Stay cool. We can still win!",
        [1] = "You broke the ice!",
    }},
    [229] = {source = 229, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = "I felt that one!",
        [19] = "Show them our strength!",
        [20] = "Dig deep! One more push!",
        [1] = "All that training, and I lost!",
    }},
    [230] = {source = 230, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = "Clever. Very clever.",
        [19] = "Let's give them a scare!",
        [20] = "Don't count us out yet!",
        [1] = "Ha! You've got spirit!",
    }},
    [231] = {source = 231, slots = {1, 2, 3, 4, 4}, lines = {
        [17] = "A bold move!",
        [19] = "Show them the power of dragons!",
        [20] = "Hold on! There's still a chance!",
        [1] = "You've earned my respect.",
    }},
    [434] = {source = 434, slots = {1, 2, 3, 4, 5, 6}, lines = {
        [1] = "I gave it everything I had!",
    }},
    -- Red. Copy a native record that holds four Pokémon, basic AI and no item.
    [491] = {source = 89, slots = {1, 2, 3, 4}, intro = 38, lines = {
        [17] = "...!",
        [20] = "...!",
        [1] = "...",
    }},
    [575] = {source = 575, slots = {1, 2, 3, 4, 5}, lines = {
        [1] = "That's quite a team!",
    }},
    -- Manoir. Six adversaires, IA avancée et aucune potion dans le sac de Red.
    [594] = {source = 591, slots = {1, 2, 3, 4, 5, 6}, intro = 38, lines = {
        [17] = "...!", [19] = "...", [20] = "...!", [1] = "...",
    }},
    [591] = {source = 591, slots = {1, 2, 3, 4, 5, 6}, lines = {
        [17] = "I knew you'd try that!",
        [19] = "I'm still the Champion!",
        [20] = "I won't give up my title!",
        [1] = "I just became Champion...",
    }},
}

local rows = {}
return function(key, name)
    local profile = assert(profiles[key], "Unknown trainer profile")
    if not rows[key] then rows[key] = {} end
    if not rows[key][name] then
        rows[key][name] = assert(Mod.Game.CopyTrainer(name, profile.source, profile.slots,
            profile.lines, profile.intro, key))
    end
    return rows[key][name]
end
