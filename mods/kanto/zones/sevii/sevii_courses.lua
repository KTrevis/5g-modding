local L = require("campaign.kanto_text")
local classes = require("data.classes")
-- Selected teams in course order. Numbers use Black's item and ability IDs.
-- Swimmers (classes 84 and 85) wear street clothes here. Codes 40 and 41 only
-- show a swimmer in the water, and the courts have none.
-- Stat order matches Eidos (Speed last). Level is filled at battle time.
local function mon(species, ability, item, moves, ivs, evs, nature, friendship, shiny)
    return {species, 1, ability, moves[1], moves[2], moves[3], moves[4], item=item,
        training={ivs=ivs, evs=evs, nature=nature, friendship=friendship, shiny=shiny}}
end

return {
    { -- Singles
        {style=1,
            {name=L("sevii_courses.alberto"), sprite=67, class=44, team={
                mon(160, 67, 230, {57,89,242,337}, {15,15,15,15,15,15}, {0,255,0,100,155,0}, 0, 255),
                mon(115, 48, 217, {306,89,317,332}, {15,15,15,15,15,15}, {0,255,130,0,125,0}, 3, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.brandon"), sprite=11, class=2, team={
                mon(15, 68, 213, {188,41,104,332}, {15,15,15,15,15,15}, {255,0,0,0,0,255}, 13, 255),
                mon(193, 14, 213, {95,49,98,332}, {15,15,15,15,15,15}, {255,0,0,0,0,255}, 13, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.jarrett"), sprite=56, class=30, team={
                mon(110, 26, 203, {153,188,194,85}, {10,10,10,10,10,10}, {0,200,155,0,155,0}, 7, 255),
                mon(102, 34, 217, {153,78,95,202}, {10,10,10,10,10,10}, {0,0,255,0,255,0}, 7, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.cole"), sprite=0x312B, class=classes.youngster, team={
                mon(57, 72, 158, {315,69,207,2}, {20,20,20,20,20,20}, {100,0,0,200,0,210}, 10, 255),
                mon(80, 20, 158, {241,281,53,93}, {20,20,20,20,20,20}, {100,0,100,210,100,0}, 17, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.joey"), sprite=11, class=2, team={
                mon(34, 38, 237, {89,224,188,157}, {20,20,20,20,20,20}, {84,84,84,84,84,84}, 12, 255),
                mon(128, 22, 251, {89,34,317,228}, {20,20,20,20,20,20}, {84,84,84,84,84,84}, 12, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.braden"), sprite=19, class=84, team={
                mon(206, 32, 156, {352,89,157,281}, {20,20,20,20,20,20}, {255,255,0,0,0,0}, 2, 255),
                mon(186, 6, 150, {57,89,95,207}, {20,20,20,20,20,20}, {100,100,110,100,100,0}, 0, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.jac"), sprite=61, class=57, team={
                mon(52, 53, 201, {207,164,252,163}, {10,10,10,10,10,10}, {200,110,0,0,0,200}, 13, 255, true),
                mon(113, 32, 256, {53,113,34,107}, {10,10,10,10,10,10}, {255,0,0,255,0,0}, 16, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.lily"), sprite=31, class=49, team={
                mon(175, 32, 158, {204,118,216,156}, {10,10,10,10,10,10}, {255,255,0,0,0,0}, 12, 255),
                mon(143, 17, 234, {204,205,216,156}, {10,10,10,10,10,10}, {255,255,0,0,0,0}, 12, 255),
            }},
        },
    },
    { -- Doubles
        {style=2,
            {name=L("sevii_courses.jen") .. " & " .. L("sevii_courses.kira"), sprite=15, class=3, partner=15, team={
                mon(135, 10, 217, {98,85,24,42}, {10,10,10,10,10,10}, {0,255,0,255,0,0}, 16, 255),
                mon(196, 28, 213, {113,115,270,94}, {10,10,10,10,10,10}, {255,0,0,0,0,255}, 10, 255, true),
            }},
        },
        {style=2,
            {name=L("sevii_courses.jo") .. " & " .. L("sevii_courses.haley"), sprite=46, class=51, partner=31, team={
                mon(65, 28, 203, {7,105,94,241}, {20,20,20,20,20,20}, {255,0,255,0,0,0}, 5, 255),
                mon(229, 48, 230, {46,53,44,182}, {20,20,20,20,20,20}, {0,0,255,0,0,255}, 10, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.ric") .. " & " .. L("sevii_courses.rene"), sprite=46, class=51, partner=31, team={
                mon(76, 5, 232, {280,350,91,182}, {20,20,20,20,20,20}, {255,255,0,0,0,0}, 2, 255),
                mon(68, 62, 232, {238,69,317,182}, {20,20,20,20,20,20}, {255,255,0,0,0,0}, 3, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.isac") .. " & " .. L("sevii_courses.mag"), sprite=30, class=50, partner=31, team={
                mon(221, 12, 237, {89,59,246,34}, {20,20,20,20,20,20}, {0,255,0,0,0,255}, 3, 255),
                mon(169, 39, 221, {202,305,19,211}, {20,20,20,20,20,20}, {0,0,0,255,0,255}, 11, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.jos") .. " & " .. L("sevii_courses.anne"), sprite=30, class=50, partner=31, team={
                mon(242, 32, 234, {113,213,216,94}, {31,31,31,31,31,31}, {255,0,0,0,255,0}, 22, 255),
                mon(59, 22, 249, {257,245,46,91}, {31,31,31,31,31,31}, {210,0,0,0,100,200}, 11, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.emy") .. " & " .. L("sevii_courses.alek"), sprite=15, class=3, partner=0x312B, team={
                mon(217, 62, 157, {156,173,91,163}, {20,20,20,20,20,20}, {255,0,0,0,0,255}, 13, 255),
                mon(162, 51, 253, {53,133,351,163}, {20,20,20,20,20,20}, {255,0,0,0,0,255}, 14, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.axe") .. " & " .. L("sevii_courses.ren"), sprite=17, class=85, partner=19, team={
                mon(171, 10, 213, {240,57,87,58}, {20,20,20,20,20,20}, {0,0,0,255,0,255}, 10, 255),
                mon(148, 61, 253, {87,57,59,200}, {20,20,20,20,20,20}, {0,0,50,255,50,155}, 10, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.geb") .. "&" .. L("sevii_courses.megan"), sprite=30, class=50, partner=31, team={
                mon(130, 22, 203, {63,349,86,85}, {20,20,20,20,20,20}, {0,255,155,0,100,0}, 0, 255),
                mon(112, 31, 217, {89,182,224,157}, {20,20,20,20,20,20}, {255,0,0,0,255,0}, 22, 255),
            }},
        },
    },
    { -- Knockout
        {style=3,
            {name=L("sevii_courses.jordy"), sprite=62, class=72, team={
                mon(240, 49, 255, {108,109,53,103}, {10,10,10,10,10,10}, {210,30,30,210,30,0}, 17, 0),
            }},
            {name=L("sevii_courses.ernest"), sprite=62, class=72, team={
                mon(175, 32, 217, {218,104,92,186}, {10,10,10,10,10,10}, {210,210,45,0,45,0}, 2, 0),
            }},
            {name=L("sevii_courses.gabriel"), sprite=61, class=57, team={
                mon(238, 12, 213, {186,195,92,213}, {10,10,10,10,10,10}, {110,0,200,0,200,0}, 22, 0),
            }},
        },
        {style=3,
            {name=L("sevii_courses.mike"), sprite=64, class=74, team={
                mon(6, 66, 232, {337,232,332,200}, {15,15,15,15,15,15}, {200,200,0,0,0,110}, 3, 255),
            }},
            {name=L("sevii_courses.rebecca"), sprite=31, class=49, team={
                mon(136, 18, 251, {231,175,44,38}, {15,15,15,15,15,15}, {255,0,255,0,0,0}, 8, 255),
            }},
            {name=L("sevii_courses.nicolas"), sprite=46, class=51, team={
                mon(62, 11, 221, {34,91,25,68}, {15,15,15,15,15,15}, {110,100,100,0,100,100}, 13, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.camryn"), sprite=15, class=3, team={
                mon(241, 47, 251, {208,280,34,247}, {20,20,20,20,20,20}, {84,84,84,84,84,84}, 12, 255),
            }},
            {name=L("sevii_courses.natalia"), sprite=84, class=65, team={
                mon(45, 34, 156, {230,213,80,188}, {20,20,20,20,20,20}, {84,84,84,84,84,84}, 12, 255),
            }},
            {name=L("sevii_courses.kathleen"), sprite=31, class=49, team={
                mon(131, 75, 157, {57,59,94,87}, {20,20,20,20,20,20}, {84,84,84,84,84,84}, 12, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.brennan"), sprite=67, class=44, team={
                mon(113, 32, 155, {352,135,107,86}, {10,10,10,10,10,10}, {255,0,255,0,0,0}, 5, 255),
            }},
            {name=L("sevii_courses.kaden"), sprite=63, class=29, team={
                mon(119, 41, 149, {32,224,48,97}, {10,10,10,10,10,10}, {255,0,0,0,255,0}, 23, 255, true),
            }},
            {name=L("sevii_courses.emanuel"), sprite=44, class=76, team={
                mon(134, 11, 253, {57,58,213,44}, {10,10,10,10,10,10}, {0,0,0,255,255,0}, 20, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.maura"), sprite=84, class=65, team={
                mon(29, 38, 158, {242,91,260,213}, {15,15,15,15,15,15}, {0,0,255,0,255,0}, 22, 255),
            }},
            {name=L("sevii_courses.mikaela"), sprite=15, class=3, team={
                mon(30, 38, 220, {351,242,34,68}, {15,15,15,15,15,15}, {0,255,155,0,100,0}, 22, 255),
            }},
            {name=L("sevii_courses.flint"), sprite=73, class=52, team={
                mon(31, 38, 220, {85,242,276,57}, {15,15,15,15,15,15}, {0,200,110,100,100,0}, 7, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.ben"), sprite=56, class=30, team={
                mon(181, 9, 253, {85,25,68,34}, {20,20,20,20,20,20}, {0,200,150,10,150,0}, 7, 255),
            }},
            {name=L("sevii_courses.camden"), sprite=73, class=52, team={
                mon(210, 22, 220, {85,242,89,317}, {20,20,20,20,20,20}, {0,255,55,100,100,0}, 2, 255),
            }},
            {name=L("sevii_courses.zackery"), sprite=73, class=52, team={
                mon(200, 26, 203, {94,288,109,194}, {20,20,20,20,20,20}, {0,0,0,105,255,150}, 10, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.priscilla"), sprite=15, class=3, team={
                mon(118, 41, 158, {352,224,48,58}, {10,10,10,10,10,10}, {110,100,100,100,100,0}, 0, 0),
            }},
            {name=L("sevii_courses.charlotte"), sprite=84, class=65, team={
                mon(211, 38, 217, {56,188,247,194}, {10,10,10,10,10,10}, {100,100,0,100,210,0}, 0, 255),
            }},
            {name=L("sevii_courses.shania"), sprite=17, class=85, team={
                mon(226, 33, 219, {57,58,109,213}, {10,10,10,10,10,10}, {0,0,0,255,255,0}, 15, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.chelsea"), sprite=31, class=49, team={
                mon(121, 30, 204, {94,58,127,105}, {31,31,31,31,31,31}, {255,0,0,255,0,0}, 16, 255),
            }},
            {name=L("sevii_courses.trenton"), sprite=30, class=50, team={
                mon(59, 22, 158, {245,126,242,332}, {31,31,31,31,31,31}, {0,255,0,255,0,0}, 4, 255),
            }},
            {name=L("sevii_courses.albert"), sprite=30, class=50, team={
                mon(3, 65, 203, {202,73,92,34}, {31,31,31,31,31,31}, {255,0,0,255,0,0}, 17, 255),
            }},
        },
    },
    { -- Mixed
        {style=1,
            {name=L("sevii_courses.allyson"), sprite=31, class=49, team={
                mon(121, 30, 157, {57,94,86,105}, {31,31,31,31,31,31}, {0,0,0,255,255,0}, 15, 255),
                mon(230, 33, 150, {57,58,225,156}, {31,31,31,31,31,31}, {0,0,100,255,155,0}, 15, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.lorenzo"), sprite=56, class=30, team={
                mon(97, 15, 203, {9,7,8,94}, {15,15,15,15,15,15}, {0,0,155,200,155,0}, 15, 255),
                mon(94, 26, 234, {85,247,95,92}, {15,15,15,15,15,15}, {0,200,0,55,155,100}, 11, 255),
            }},
        },
        {style=1,
            {name=L("sevii_courses.owen"), sprite=73, class=52, team={
                mon(135, 10, 213, {86,85,104,92}, {10,10,10,10,10,10}, {0,0,255,0,155,100}, 5, 255),
                mon(233, 36, 203, {86,192,94,105}, {10,10,10,10,10,10}, {0,0,125,255,130,0}, 5, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.geb") .. "&" .. L("sevii_courses.megan"), sprite=30, class=50, partner=31, team={
                mon(31, 38, 230, {57,89,276,157}, {20,20,20,20,20,20}, {110,100,100,100,100,0}, 0, 255),
                mon(34, 38, 230, {57,224,85,58}, {20,20,20,20,20,20}, {110,100,100,100,100,0}, 0, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.kat") .. " & " .. L("sevii_courses.kipp"), sprite=17, class=85, partner=19, team={
                mon(222, 55, 217, {91,243,105,109}, {10,10,10,10,10,10}, {155,0,100,0,255,0}, 23, 255),
                mon(99, 75, 217, {291,106,43,133}, {10,10,10,10,10,10}, {255,0,0,0,255,0}, 20, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.chelsea"), sprite=31, class=49, team={
                mon(166, 68, 201, {318,129,332,92}, {31,31,31,31,31,31}, {0,255,0,0,0,255}, 1, 255),
            }},
            {name=L("sevii_courses.trenton"), sprite=30, class=50, team={
                mon(130, 22, 158, {89,127,59,63}, {31,31,31,31,31,31}, {0,255,0,255,0,0}, 11, 255),
            }},
            {name=L("sevii_courses.albert"), sprite=30, class=50, team={
                mon(248, 45, 203, {89,242,87,126}, {31,31,31,31,31,31}, {255,255,0,0,0,0}, 1, 255),
            }},
        },
        {style=2,
            {name=L("sevii_courses.ric") .. " & " .. L("sevii_courses.rene"), sprite=46, class=51, partner=31, team={
                mon(106, 7, 232, {317,136,339,182}, {20,20,20,20,20,20}, {255,255,0,0,0,0}, 2, 255),
                mon(107, 51, 232, {183,9,104,182}, {20,20,20,20,20,20}, {255,255,0,0,0,0}, 3, 255),
            }},
        },
        {style=3,
            {name=L("sevii_courses.mike"), sprite=64, class=74, team={
                mon(6, 66, 232, {337,232,332,200}, {15,15,15,15,15,15}, {200,200,0,0,0,110}, 3, 255),
            }},
            {name=L("sevii_courses.rebecca"), sprite=31, class=49, team={
                mon(31, 38, 251, {276,332,280,68}, {15,15,15,15,15,15}, {110,100,100,0,100,100}, 23, 255),
            }},
            {name=L("sevii_courses.nicolas"), sprite=46, class=51, team={
                mon(62, 11, 221, {34,91,25,68}, {15,15,15,15,15,15}, {110,100,100,0,100,100}, 13, 255),
            }},
        },
    },
}
