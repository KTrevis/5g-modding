-- The light of Kanto. An ambience names its settings (mods/visual-effects/README.md
-- lists them); `zones` and `area` say where it reigns. To change the look of a
-- place, change its ambience here, or define another one and give it the zone.
local look = require("mods.visual-effects.look")
local define, zones, area = look.define, look.zones, look.area

-- Lights -----------------------------------------------------------------
-- Textures that shine, wherever a map uses them. By day the outdoor ambiences
-- have `glow` and `lamps` at zero: the windows light up at dusk.
local amber, sky_glass = {0xffb45c, .8}, {0x9cccff, .38}
-- Windows of houses, shops and gatehouses.
look.texture({0x743EA104, 0x04E0B48D, 0x515E2B4D, 0x97710B7F}, {emit=amber, keep=.15, radius=4, halo=.16})
look.texture({0xDAEB0E31}, {emit=amber, keep=.2, from=0xdcdcf4, range=.32, radius=4, halo=.16})
-- A soft reflection on the lab window's dark metal trim. Only the glass casts light.
look.texture({0x75B50B8D}, {emit={0xb8daff, .24}, keep=.35})
-- The Pokémon Tower's windows.
look.texture({0xA82FBD25}, {emit=amber, from=0xffd500, range=.25, radius=3.5, halo=.2})
-- Street lamps, by the halo the game draws round them.
look.texture({0xA8F48F2F, 0x9952127D}, {emit={0xffc470, .42}, radius=7, halo=.3})
-- The glass front of Pokémon Centers.
look.texture({0x3CD4BEED, 0x0FACA198, 0xA20F7165, 0xC079CAC9}, {emit=sky_glass, keep=.9, radius=5, halo=.12})
-- Its sides in a battle: one picture, made by the engine, of which only the glass glows.
look.texture({0xAEC3E559}, {emit=sky_glass, keep=.9, from=0x58a8dc, range=.45})
-- Screens: televisions, computers, machines.
look.texture({0x58E88DED}, {emit={0x6090ff, .7}, from=0x20306c, range=.22, radius=3, halo=.2})
look.texture({0xCB94A564}, {emit={0xffa850, .5}, from=0xf0b060, range=.2, radius=2.5, halo=.2})
look.texture({0x54952F68, 0x73695364}, {emit={0x40e0d8, .5}, from=0x18a8a4, range=.25, radius=2, halo=.15})
look.texture({0xD964854F}, {emit={0x40c0ff, .6}, from=0x20b8f8, range=.3, radius=2.5, halo=.2})
look.texture({0x8019FC56, 0x77622C48}, {emit={0x50a0ff, .4}, keep=1, radius=2.5, halo=.12})
look.texture({0xA36E6789, 0xA3FE3FD5}, {emit={0x60f0ff, .6}, from=0x40f8f8, range=.4, radius=2.5, halo=.2})
look.texture({0xC56DABB4}, {emit={0xb8f040, .4}, keep=.8, from=0xc0f020, range=.35, radius=2, halo=.15})
look.texture({0x6FC14636, 0x8EB4F579, 0xC01E1E1E}, {emit={0xffe880, 1.2}, from=0xf8f0a0, range=.3})
look.texture({0x6C6141ED, 0x4BF13288}, {emit={0x30ff50, 1}, from=0x10f020, range=.35})
look.texture({0x7FB42681}, {emit={0x40ff60, .8}, from=0x40f860, range=.45, radius=3, halo=.35})
look.texture({0x1C179D80}, {emit={0x30ff90, .8}, from=0x10f890, range=.35, radius=3, halo=.35})
look.texture({0x417B1098}, {emit={0xff8020, .9}, from=0xf88810, range=.35, radius=3, halo=.35})
-- The arrows of the Viridian gym's floor.
look.texture({0x2F72B315}, {emit={0xd8ff80, .6}, keep=.9})
-- Lava, and the seals on the floor of the Elite Four.
look.texture({0x0BEA9FAA, 0x68191875}, {emit={0xff7a30, .7}, keep=.9, radius=5, halo=.12})
look.texture({0x96AE6368}, {emit={0xff9030, 1.5}, keep=.5})
look.texture({0x3F7D0108}, {emit={0x80d8ff, .8}, keep=.7})
look.texture({0x572ADFCA}, {emit={0xb080ff, .9}, keep=.7})
look.texture({0x5BA683D7, 0x875C7488}, {emit={0xff9050, .8}, keep=.7})
look.texture({0xD2F588AC}, {emit={0x40e0ff, .9}, from=0x28f0ff, range=.3, radius=3, halo=.2})
look.texture({0x66C850E4}, {emit={0x9060ff, .9}, from=0x8040f8, range=.3, radius=3, halo=.2})
-- The Champion's silver seal.
look.texture({0x71371CEE}, {emit={0xb8d0ff, .12}, keep=.9, radius=3, halo=.05})
-- The gates of the Cinnabar gym.
look.texture({0xD443F762}, {emit={0xff9a30, .7}, keep=.6, radius=4, halo=.3})
-- The crystal balls of the Name Rater.
look.texture({0xFE43B82A}, {emit={0xffdc90, .8}, keep=.6, radius=5, halo=.7})
-- Across the bay from the S.S. Anne: lit windows, the lights of Cycling Road
-- and the stars hidden in the blue of the sky.
look.texture({0xC111E4CD}, {emit={0xffc870, 1.6}, keep=.1})
look.texture({0x0DAA18F2}, {emit={0xfff2d0, 1.3}, from=0x189cf6, range=.05})
-- Water.
look.texture({0x306D5EF2, 0x05DFCFF4, 0x4D953C48}, {water=true})

-- Outdoors ---------------------------------------------------------------
-- The shadows painted on the maps fall to the right and towards the camera, so
-- every sun and moon outdoors shines from the north-west.
define("day", {
    sun={from=312, height=46}, sunColor={0xffe9c4, .95}, shadow=.88, shadowSoft=2.2, relief=.55,
    skyColor={0xc4d8ff, .62}, groundColor={0xd8c8a0, .42}, tint=.7,
    cookie=.42, cookieSize=300, cookieSpeed=.05, lamps=0, glow=0,
    fogColor={0xbfdcff, .9}, fogDensity=.012,
    shafts=.05, rim=.5, bloom=.5, bloomThreshold=.8, focusBlur=13, focusNear=3.5, focusFar=5,
    occlusion=.9, exposure=1.08, contrast=1.1, saturation=1.12,
    gain={1.03, 1.0, .96}, lift={0, .006, .02}, vignette=.3, water=1,
})
define("dawn", {
    extends="day", sun={from=300, height=30}, sunColor={0xffd0a4, 1.2}, skyColor={0xc4bcf4, .7},
    groundColor={0xc9a0a0, .4}, tint=.45, cookie=.3, lamps=.5, glow=.6, halo=.5,
    fogColor={0xffd2c0, .8}, fogDensity=.02, mist=.3, mistHeight=12, shafts=.1,
    bloom=.65, gain={1.04, .99, .98}, lift={.015, .005, .03},
})
define("dusk", {
    extends="day", sun={from=296, height=28}, sunColor={0xffb066, 1.75}, skyColor={0xa79cf0, .85},
    groundColor={0xb08088, .5}, tint=.18, cookie=.25, lamps=.8, glow=.9, halo=.7,
    fogColor={0xf0a08c, .6}, fogDensity=.016, shafts=.10, rim=.9, saturation=1.05,
    bloom=.7, gain={1.04, .99, .95}, lift={.02, .004, .035}, vignette=.38,
})
define("night", {
    extends="day", sun={from=318, height=50}, sunColor={0xc0d4ff, .8}, skyColor={0xa4b8ff, .62},
    groundColor={0x7080b8, .4}, tint=.2, cookie=.3, lamps=1.25, glow=1, halo=.8,
    playerColor={0xffdcb0, .12}, playerRadius=64,
    fogColor={0x2a3c78, .5}, fogDensity=.02, shafts=.03, rim=.8,
    bloom=.9, bloomThreshold=.7, exposure=1.1, contrast=1.12, saturation=.96,
    gain={.96, 1, 1.06}, lift={0, .010, .035}, vignette=.45,
})
local country = {dawn="dawn", day="day", dusk="dusk", night="night"}

-- By the sea: more sky, more glitter, a salt haze far off.
define("sea", {
    extends="day", sunColor={0xfff0d0, 1.05}, skyColor={0xb4dcff, .72}, cookieSize=420,
    fogColor={0xd2ecff, 1}, fogDensity=.02, water=1.5, bloom=.6, gain={1.01, 1.01, .99},
})
define("sea dawn", {extends="dawn", water=1.7, fogDensity=.026})
define("sea dusk", {extends="dusk", water=1.9, sunColor={0xffa85c, 1.9}, fogDensity=.022})
define("sea night", {extends="night", water=1.9, sunColor={0xc6dcff, .95}})
local coast = {dawn="sea dawn", day="sea", dusk="sea dusk", night="sea night"}
-- The bow of the S.S. Anne: the far shore stays sharp behind a thin haze.
define("bow", {extends="sea", focusBlur=1.2, focusFar=140, fogDensity=.0035, cookie=0, shafts=0, occlusion=.2})
define("bow dawn", {extends="sea dawn", focusBlur=1.2, focusFar=140, fogDensity=.0035, cookie=0, shafts=0, occlusion=.2})
define("bow dusk", {extends="sea dusk", focusBlur=1.2, focusFar=140, fogDensity=.0035, cookie=0, shafts=0, occlusion=.2})
define("bow night", {extends="sea night", water=1.2, exposure=.92, focusBlur=1.2, focusFar=140, fogDensity=.0035, cookie=0, shafts=0, occlusion=.2})
local bow = {dawn="bow dawn", day="bow", dusk="bow dusk", night="bow night"}

-- Bare rock: a hard, high sun and dust.
define("mountain", {
    extends="day", sunColor={0xffe4b4, 1.15}, skyColor={0xb8cff4, .5}, shadow=.94, cookie=.3,
    fogColor={0xf0dcc0, .8}, fogDensity=.018, contrast=1.14,
})
local rock = {dawn="dawn", day="mountain", dusk="dusk", night="night"}

-- Under the trees: broken light on the ground and shafts in the air.
define("forest", {
    extends="day", sunColor={0xfff0b8, 1.35}, skyColor={0xa8dcc0, .5}, groundColor={0x7f9a60, .4},
    cookie=.85, cookieSize=52, cookieSpeed=.3, cookieLeaves=1, shafts=.26,
    fogColor={0x9fcfa8, .45}, fogDensity=.03, mist=.25, mistHeight=14,
    bloom=.7, gain={1.02, 1.02, .93}, lift={0, .012, .012}, vignette=.42,
})
define("forest dusk", {
    extends="forest", sun={from=296, height=30}, sunColor={0xffb468, 2.1}, skyColor={0xa8a0e0, .66},
    groundColor={0x906c70, .4}, tint=.2, fogColor={0xc88c70, .4}, lamps=.9, glow=1, halo=.7,
})
define("forest night", {
    extends="night", sunColor={0xb4dcff, 1.3}, cookie=.8, cookieSize=52, cookieSpeed=.25, cookieLeaves=1,
    shafts=.10, fogColor={0x1c4a5c, .5}, fogDensity=.035, mist=.4, mistHeight=14, vignette=.5,
})
local woods = {dawn="forest dusk", day="forest", dusk="forest dusk", night="forest night"}

-- Lavender: the sun hardly comes through, and a violet mist lies on the ground.
define("haunted", {
    extends="day", sunColor={0xf0e4ff, .62}, skyColor={0xc0b8e0, .60}, groundColor={0x9888b0, .42},
    cookie=.6, cookieSize=200, cookieSpeed=.09, fogColor={0xa79cc8, .55}, fogDensity=.035,
    mist=.55, mistHeight=13, shafts=.08, saturation=.88, lamps=.6, glow=.6, halo=.8,
    gain={1, .98, 1.03}, lift={.012, .002, .03}, vignette=.5,
})
define("haunted night", {
    extends="night", sunColor={0xd0ccff, .85}, skyColor={0xb8b0e4, .55}, fogColor={0x584c90, .5},
    fogDensity=.04, mist=.65, mistHeight=13, cookie=.55, cookieSize=200, cookieSpeed=.09, saturation=.82,
    gain={1.01, .98, 1.04}, lift={.012, .002, .035}, vignette=.55,
})
local haunted = {day="haunted", night="haunted night"}

-- Indigo Plateau: cold, clear and white.
define("snowfield", {
    extends="day", sunColor={0xfff4e4, .95}, skyColor={0xb8d8ff, .72}, fogColor={0xe4f0ff, 1},
    fogDensity=.028, bloom=.7, saturation=1.02, gain={.98, 1, 1.04},
})
define("snowfield night", {extends="night", sunColor={0xd4e6ff, 1}, fogColor={0x50689c, .6}, fogDensity=.03})
local plateau = {dawn="dawn", day="snowfield", dusk="dusk", night="snowfield night"}
-- Mt. Silver: HeartGold's snow is almost white, so the light stays low.
define("peak", {
    extends="snowfield", sunColor={0xfff4e4, .62}, skyColor={0xa8c4f0, .5}, fogColor={0xc4d8f0, 1},
    fogDensity=.014, mist=0, shafts=0, bloom=.3, bloomThreshold=.95, exposure=.86,
})
define("peak night", {extends="snowfield night", mist=0, shafts=0})
local peak = {dawn="peak", day="peak", dusk="peak", night="peak night"}

-- Under a volcano: a low red light from the ground, soot in the sky.
define("volcano", {
    extends="mountain", sunColor={0xffc48c, .95}, skyColor={0xd0b0b0, .5}, groundColor={0xff7840, .5},
    fogColor={0xc08468, .55}, fogDensity=.032, lamps=1, glow=1, halo=.8, shafts=.09,
    gain={1.05, .98, .93}, lift={.02, .003, 0}, vignette=.42,
})
define("volcano night", {
    extends="night", groundColor={0xff6a38, .55}, skyColor={0x8c84c8, .5}, fogColor={0x58282c, .6},
    fogDensity=.03, gain={1.04, .97, 1}, lift={.03, .004, .01},
})
local volcano = {day="volcano", night="volcano night"}

-- Sand and ruins, white with heat.
define("desert", {
    extends="day", sunColor={0xffe6ac, 1.35}, skyColor={0xd4d4e8, .55}, groundColor={0xf0cc90, .5}, cookie=.2,
    fogColor={0xffe4b0, .9}, fogDensity=.03, bloom=.75, gain={1.05, 1, .92},
})
local desert = {dawn="dawn", day="desert", dusk="dusk", night="night"}

-- Birth Island: a sky from elsewhere.
define("aurora", {
    extends="night", sunColor={0xffc4ec, .9}, skyColor={0x98d4ff, .7}, groundColor={0xc070d0, .5},
    fogColor={0x6a58b8, .6}, fogDensity=.04, mist=.4, water=2, bloom=1.1, lift={.02, .005, .045},
})

zones({428, 434, 473, 545, 575, 458, 620, 443}, country)
zones({429, 440, 468, 469, 471, 495, 515, 518, 521, 527, 530, 533, 536, 542, 748}, country)
zones({675}, bow)
zones({524, 539, 650, 725, 726, 740, 741, 747, 804, 811, 812, 813, 814, 815, 816, 817, 819, 820, 821,
    822, 823, 824, 825, 826, 827, 810}, coast)
zones({451, 452, 454, 509, 514, 750, 968, 969, 972, 983}, rock)
zones({442, 680, 681, 682, 683, 887, 888}, woods)
zones({496}, haunted)
zones({754}, plateau)
zones({971, 977}, peak)
zones({870, 874}, volcano)
zones({818}, "aurora")
area(810, function(_, z) return z < 34 end, volcano)
area(813, function(x, z) return x >= 38 and z < 38 end, plateau)
area(815, function(x, z) return x >= 50 and z < 170 end, woods)
area(815, function(_, z) return z >= 170 end, desert)
area(816, function(x, z) return z >= 166 or x >= 60 and z >= 94 end, desert)

-- Rooms ------------------------------------------------------------------
-- The light comes from the front and the left: a sun behind the back wall
-- would leave the whole room in its shadow.
define("room", {
    sun={from=222, height=58}, sunColor={0xffe6bc, 1.05}, shadow=.8, shadowSoft=3.5, relief=.45,
    skyColor={0xf4ecf0, .5}, groundColor={0xd0b49c, .36}, tint=1,
    cookie=.68, cookieSize=104, cookieSpeed=0, cookieLeaves=2,
    lamps=.7, glow=.7, halo=.5, rim=.4, bloom=.45, bloomThreshold=.9, focusBlur=9, focusNear=4, focusFar=5.5,
    occlusion=1.3, exposure=1, contrast=1.14, saturation=1.04, gain={1.03, 1, .96}, vignette=.46, water=1,
})
define("room evening", {
    extends="room", sunColor={0xffcc98, .42}, cookie=0, skyColor={0xecd0bc, .52}, groundColor={0xb89478, .4},
    playerColor={0xffc888, .30}, playerRadius=125, lamps=1.3, glow=1.1, halo=.9, bloom=.75,
    bloomThreshold=.75, gain={1.05, .99, .93}, lift={.01, .003, .015}, vignette=.58,
})
local home = {dawn="room evening", day="room", dusk="room evening", night="room evening"}

-- Clean and white: Pokémon Centers, laboratories, offices.
define("bright", {
    extends="room", sunColor={0xfff4e0, .7}, skyColor={0xeef4ff, .56}, groundColor={0xccd4e4, .42},
    cookie=.5, gain={1, 1, 1}, saturation=1.04, vignette=.36, bloom=.5,
})
define("bright evening", {
    extends="bright", sunColor={0xffe8cc, .42}, cookie=0, skyColor={0xdce4f8, .52}, lamps=1.1, glow=1,
    vignette=.45,
})
-- By day their windows show the sky. The warm light of the houses' comes in the evening.
look.texture({0x743EA104}, {emit=sky_glass, keep=.9, radius=5, halo=.12}, "bright")
local clean = {dawn="bright evening", day="bright", dusk="bright evening", night="bright evening"}

-- Pokémon Centers have glass along both sides. The sun crosses the room from the
-- east windows to the west ones, and the moon follows at night. The bearing and
-- the height of each hour set where the panes fall on the floor. Every other window
-- also throws a beam through the air.
local glass = {0x743EA104}
define("center", {
    extends="bright", room={12, 0, 228, 330}, ceiling=128, cookie=0, shadow=1, shadowSoft=1.6,
    sunColor={0xffeccc, .68}, skyColor={0xe8f0ff, .7}, groundColor={0xd4d4dc, .5}, shafts=.035, bloom=.35,
    beams=.45, beamAt=62, beamStep=64,
})
define("center low sun", {
    extends="center", sunColor={0xffa458, .95}, skyColor={0xe4d4f0, .6}, groundColor={0xd0b0a8, .45},
    lamps=1, glow=1, shafts=.06, beams=.35, bloom=.45, gain={1.03, 1, .97}, vignette=.42,
})
define("center night", {
    extends="center", sunColor={0x88acff, .85}, skyColor={0xd4dcf8, .48}, groundColor={0xb8b8d0, .38},
    lamps=1.1, glow=1, shafts=.03, playerColor={0xffdcb0, .18}, playerRadius=110, vignette=.48,
})
local center_sky = {
    [5]={80, 16}, [6]={84, 21}, [7]={88, 26}, [8]={92, 31}, [9]={97, 36}, [10]={102, 41}, [11]={108, 46},
    [12]={115, 50}, [13]={245, 50}, [14]={252, 46}, [15]={258, 41}, [16]={263, 36}, [17]={268, 30}, [18]={272, 24},
    [19]={277, 18}, [20]={84, 26}, [21]={90, 32}, [22]={97, 38}, [23]={106, 43}, [0]={115, 46}, [1]={245, 46},
    [2]={254, 41}, [3]={262, 35}, [4]={270, 28},
}
local center = {hours={}}
for hour = 0, 23 do
    local low, night = hour >= 5 and hour < 8 or hour >= 17 and hour < 20, hour < 5 or hour >= 20
    local name = define("center " .. hour, {
        extends=night and "center night" or low and "center low sun" or "center",
        sun={from=center_sky[hour][1], height=center_sky[hour][2]},
    })
    look.texture(glass, {
        emit=night and {0x5078d0, .3} or low and {0xffb070, .6} or sky_glass,
        keep=.9, radius=5, halo=.12, pane=true,
    }, name)
    center.hours[hour] = name
end

-- An arena under its spotlights: the middle bright, the edges dark.
define("arena", {
    extends="room", cookie=0, sunColor={0xfff0d4, .8}, skyColor={0xc8d0f0, .45}, groundColor={0x9098b8, .35}, shadow=.8,
    shadowSoft=3, occlusion=1.3, contrast=1.16, bloom=.7, shafts=.05, vignette=.58,
    playerColor={0xfff0d8, .22}, playerRadius=150,
})
define("arena stone", {extends="arena", sunColor={0xffdcac, .85}, skyColor={0xc4bcb4, .42}, gain={1.04, 1, .94}})
define("arena water", {
    extends="arena", sunColor={0xf0f6ff, .5}, skyColor={0xc4dcf4, .42}, groundColor={0x80b0d8, .36}, water=2,
    bloom=.5, bloomThreshold=1, saturation=.9, gain={1, 1, 1.02}, lift={0, .005, .015},
})
define("arena thunder", {
    extends="arena", sunColor={0xfff0a0, .85}, skyColor={0xa8b4e8, .42}, playerColor={0xffe878, .3}, bloom=.95,
})
define("arena garden", {
    extends="arena", sunColor={0xfff0b4, 1.1}, skyColor={0xb8e8b8, .5}, groundColor={0x78a058, .42},
    cookie=.6, cookieSize=48, cookieSpeed=.2, cookieLeaves=1, shafts=.14,
})
define("arena poison", {
    extends="arena", sunColor={0xe8c8ff, .7}, skyColor={0xb08cd8, .45}, groundColor={0x70a050, .4},
    playerColor={0xd8a8ff, .25}, gain={1.02, .97, 1.04}, lift={.01, 0, .02},
})
define("arena mind", {
    extends="arena", sunColor={0xffd0f0, .7}, skyColor={0xb898f0, .5}, groundColor={0xa060c8, .45},
    playerColor={0xffb0e8, .28}, bloom=1, gain={1.03, .96, 1.05}, lift={.015, 0, .025},
})
define("arena fire", {
    extends="arena", sunColor={0xffc080, .8}, skyColor={0xc88878, .42}, groundColor={0xff6830, .6},
    playerColor={0xffa050, .3}, lamps=1.6, glow=1.6, halo=1.2, bloom=1, gain={1.07, .98, .9}, lift={.015, 0, 0},
})
define("arena shadow", {
    extends="arena", sunColor={0xc0b0f0, .65}, skyColor={0x8074c0, .42}, groundColor={0x504080, .4},
    playerColor={0xd0b8ff, .25}, mist=.4, mistHeight=10, fogColor={0x3c2c70, .5}, vignette=.65,
    gain={.99, .96, 1.07}, lift={.008, 0, .025},
})
-- The Champion's marble: a cold, clear light over the dark pool.
define("arena silver", {
    extends="arena", sunColor={0xf4f7ff, .62}, skyColor={0xc4d4f8, .44}, groundColor={0x8098c8, .38}, water=.7,
    playerColor={0xf0f4ff, .2}, bloom=.5, bloomThreshold=1, saturation=1, gain={.98, 1, 1.04}, lift={0, .003, .015},
})
define("arena ice", {
    extends="arena water", sunColor={0xf4f8ff, .55}, fogColor={0xc0dcf0, .5}, mist=.3, mistHeight=9, bloom=.7,
})

-- The Pokémon Tower grows darker and colder with each floor.
define("tower", {
    extends="room", sunColor={0xe8e0ff, .55}, skyColor={0xc4bcd8, .42}, groundColor={0x706888, .32}, cookie=0,
    playerColor={0xffd4a8, .30}, playerRadius=110, fogColor={0x6c5c98, .45}, mist=.4, mistHeight=11,
    lamps=1.6, glow=1.5, halo=1.3, shadow=.85, occlusion=1.5, bloom=.9, saturation=.84, exposure=1.06,
    gain={1.01, .98, 1.03}, lift={.006, 0, .018}, vignette=.64,
})
define("tower mist", {
    extends="tower", sunColor={0xd0c8ff, .45}, skyColor={0xa8a0cc, .36}, fogColor={0x7868a8, .5}, mist=.75,
    mistHeight=14, playerColor={0xffcc98, .42}, vignette=.72,
})
-- A house nobody lives in: dust in the light of its broken windows.
define("ruin", {
    extends="room", sunColor={0xffd49c, 1.0}, skyColor={0xb8a89c, .4}, groundColor={0x806450, .35},
    cookie=.75, cookieSize=70, cookieSpeed=.02, cookieLeaves=1, shafts=.12, shadow=.85, occlusion=1.4,
    saturation=.98, gain={1.05, .99, .91}, vignette=.6,
})
-- The hideouts of Team Rocket, and a power plant left to itself.
define("machine", {
    extends="room", cookie=0, sunColor={0xd4e4f4, .5}, skyColor={0xa8b8d0, .45}, groundColor={0x607088, .4},
    playerColor={0xe8f0ff, .15}, playerRadius=120, lamps=1.6, glow=1.6, halo=1.2, occlusion=1.4,
    saturation=1, contrast=1.16, bloom=.9, gain={.97, 1.01, 1.03}, vignette=.58,
})
define("electric", {extends="machine", sunColor={0xfff0b0, .6}, playerColor={0xffe88c, .25}, shafts=.05})
-- Slot machines, signs and velvet.
define("neon", {
    extends="room", cookie=0, sunColor={0xffd0b8, .5}, skyColor={0xc8a0e0, .48}, groundColor={0xb05890, .42},
    playerColor={0xffb8e0, .15}, playerRadius=140, lamps=1.6, glow=1.8, halo=1.2, bloom=1.1, saturation=1.2,
    gain={1.03, .97, 1.03}, vignette=.55,
})
-- A long corridor under the ground, lit from place to place.
define("passage", {
    extends="room", sunColor={0xffe0b4, .55}, skyColor={0xb0b8d0, .42}, groundColor={0x707890, .35},
    cookie=.6, cookieSize=90, cookieSpeed=0, playerColor={0xffdca8, .22}, playerRadius=110,
    occlusion=1.3, vignette=.6,
})
-- Varnished wood and brass.
define("ship", {
    extends="room", sunColor={0xffdca4, .7}, skyColor={0xf0d8c0, .52}, groundColor={0xb08058, .45},
    gain={1.05, 1, .92}, bloom=.65, vignette=.5,
})
define("glory", {
    extends="arena", sunColor={0xffe4a0, 1.1}, skyColor={0xe0c8f0, .5}, groundColor={0xc09060, .45},
    playerColor={0xffe0a0, .3}, bloom=1.1, bloomThreshold=.7, shafts=.12, gain={1.05, 1, .93},
})
-- Chambers cut in the stone of the Tanoby Ruins.
define("chamber", {
    extends="room", sunColor={0xffdc98, 1.0}, skyColor={0xa898b8, .36}, groundColor={0x806850, .32},
    cookie=.7, cookieSize=70, cookieSpeed=0, cookieLeaves=1, shafts=.12, playerColor={0xffc880, .3},
    playerRadius=100, occlusion=1.4, vignette=.65,
})

local function range(first, last)
    local out = {}
    for zone = first, last do out[#out+1] = zone end
    return out
end
zones({430, 431, 432, 435, 436, 437, 441, 448, 449, 450, 459, 460, 461, 462, 466, 467, 470, 472, 474, 475, 479,
    480, 493, 498, 499, 500, 501, 525, 537, 546, 549, 550, 552, 597, 598, 599, 622, 626, 627, 628, 629, 684, 685,
    686, 687, 688, 772, 831, 832, 836, 837, 841, 842, 843, 844, 845, 849, 850, 851, 852, 855, 856, 857, 861, 862,
    863, 867, 868, 869, 980}, home)
zones({591, 592, 593, 594, 595, 465, 548, 478, 585}, home)
zones({433, 444, 445, 624, 728, 729, 730, 731, 732, 840, 848, 860, 866, 577, 578, 579, 580, 581, 582, 583, 956,
    966, 522, 523, 538, 543, 623, 710, 712, 714, 715, 716, 717, 718, 720, 749, 795, 796, 700, 702, 704, 705,
    755, 981, 982, 984}, clean)
zones({439, 447, 453, 463, 492, 497, 510, 547, 596, 625, 727, 829, 833, 838, 846, 853, 858, 864, 978}, center)
zones({722, 723, 724, 762, 771, 797, 798, 799, 800, 801, 802, 803, 830, 834, 839, 847, 854, 859, 865, 979}, "machine")
zones(range(481, 491), clean)
zones({494}, "machine")
zones({438, 446, 476}, "arena stone")
zones({464}, "arena water")
zones({551}, "arena thunder")
zones({576}, "arena garden")
zones({621}, "arena poison")
zones({477}, "arena mind")
zones({739}, "arena fire")
zones({756}, "arena ice")
zones({757}, "arena stone")
zones({758}, "arena shadow")
zones({759}, "arena")
zones({760}, "arena silver")
zones({761}, "glory")
zones(range(957, 965), "arena")
zones({502, 503, 504}, "tower")
zones({505, 506, 507, 508}, "tower mist")
zones({735, 736, 737, 738}, "ruin")
zones({586, 587, 588, 589, 590, 967}, "machine")
zones({511}, "electric")
zones({584, 835}, "neon")
zones({701, 706}, "passage")
zones(range(651, 674), "ship")
zones({828}, "ship")
zones(range(949, 955), "chamber")

-- Caves ------------------------------------------------------------------
-- Pools of light fall through the cracks of the roof, and the player carries a
-- lantern. Each cave has its own stone and its own air.
define("cave", {
    sun={from=300, height=58}, sunColor={0xffe8c8, 1.0}, shadow=.8, shadowSoft=3, relief=.6,
    skyColor={0xa8b4d8, .42}, groundColor={0x807870, .32}, tint=.8,
    cookie=.85, cookieSize=95, cookieSpeed=.012, cookieLeaves=1,
    lamps=1.4, glow=1.4, halo=1, playerColor={0xffc890, .42}, playerRadius=120,
    fogColor={0x384058, .4}, fogDensity=.02, mist=.2, mistHeight=10, shafts=.16, rim=.6,
    bloom=.75, bloomThreshold=.75, focusBlur=11, focusNear=4, focusFar=5, occlusion=1.4,
    exposure=1.1, contrast=1.14, saturation=1.08, vignette=.62, water=1.2,
})
define("cave moon", {
    extends="cave", sunColor={0xc8ccff, 1.0}, skyColor={0x9898e0, .42}, groundColor={0x685c90, .34},
    fogColor={0x342c68, .5}, mist=.3, gain={.99, .98, 1.06}, lift={.006, .002, .022},
})
define("cave moonstone", {
    extends="cave moon", sunColor={0xdcc4ff, 1.25}, playerColor={0xe0c4ff, .4}, shafts=.24, bloom=1,
})
define("cave earth", {
    extends="cave", sunColor={0xffd8a0, 1.0}, skyColor={0xc4a890, .42}, groundColor={0x906848, .36},
    fogColor={0x584028, .4}, gain={1.05, 1, .92},
})
-- Rock Tunnel is black until Flash: the lantern only.
define("cave dark", {
    extends="cave", sunColor={0xb0c4f0, .5}, skyColor={0x8c98c8, .36}, playerColor={0xffc080, .65}, vignette=.7,
})
define("cave crystal", {
    extends="cave", sunColor={0xd8f4ff, .95}, skyColor={0xc0bce8, .45}, groundColor={0x907cc0, .4}, tint=.5,
    playerColor={0xffdcb0, .28}, fogColor={0x3c4c8c, .5}, mist=.35, shafts=.2, bloom=1.0, water=2,
    saturation=.88, gain={1, 1, 1.03}, lift={.006, .002, .022},
})
define("cave ice", {
    extends="cave", sunColor={0xf4f8ff, .55}, skyColor={0xd0dcf4, .42}, groundColor={0xa0b8e0, .36}, tint=.7,
    playerColor={0xffd8a8, .22}, fogColor={0xa8c4e4, .4}, fogDensity=.02, mist=.25, shafts=.10, bloom=.6,
    bloomThreshold=.9, exposure=.98, water=2, saturation=.86, gain={1, 1, 1.03}, lift={0, .006, .02}, vignette=.55,
})
define("cave fire", {
    extends="cave", sunColor={0xffb070, .8}, skyColor={0xb08888, .4}, groundColor={0xff6028, .6},
    playerColor={0xffa860, .35}, lamps=1.8, glow=1.8, halo=1.3, fogColor={0x702c18, .5}, fogDensity=.03,
    mist=.25, bloom=1.05, gain={1.07, .98, .9}, lift={.02, .002, 0},
})
define("cave steam", {
    extends="cave", sunColor={0xffecd4, 1.0}, skyColor={0xd8d4d8, .6}, fogColor={0xf0e8e0, .65}, fogDensity=.04,
    mist=.7, mistHeight=18, shafts=.28, water=1.5, vignette=.45,
})
define("cave lost", {
    extends="cave", sunColor={0xe8dcff, 1.0}, skyColor={0xc0b0d8, .42}, groundColor={0x907898, .36}, tint=.4,
    playerColor={0xffc890, .5}, fogColor={0x5c4c90, .45}, mist=.5, mistHeight=13, saturation=.82,
    gain={1.03, .97, 1.02}, lift={.01, 0, .025}, vignette=.68,
})
define("cave gold", {
    extends="cave", sunColor={0xffd880, 1.4}, skyColor={0xd0b0a0, .45}, groundColor={0xa87840, .4},
    fogColor={0x806030, .5}, shafts=.3, bloom=1.05, gain={1.06, 1, .9},
})
define("cave silver", {
    extends="cave ice", sunColor={0xe4f0ff, .8}, skyColor={0xb0c0e4, .4}, fogColor={0x506ca0, .5}, mist=.35,
    shafts=.18, bloom=.8, water=2.2, saturation=.85,
})

zones({455, 456}, "cave moon")
zones({457}, "cave moonstone")
zones({640, 641, 642}, "cave earth")
zones({512, 513}, "cave dark")
zones({751, 752, 753, 890, 970, 973, 974, 975, 976}, "cave")
zones({763, 764, 765, 920}, "cave crystal")
zones(range(742, 746), "cave ice")
zones(range(883, 886), "cave ice")
zones(range(921, 926), "cave earth")
zones({871, 872, 873}, "cave fire")
zones(range(875, 882), "cave fire")
zones({889}, "cave steam")
zones(range(905, 919), "cave lost")
zones({948}, "cave earth")
zones({944, 945, 946}, "cave")
zones(range(927, 931), "cave gold")
zones(range(932, 943), "cave silver")

look.start()
return look
