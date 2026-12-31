local L = require("campaign.kanto_text")
-- Every ferry pier belongs to its town or island map, so the crossing is the
-- only transition. Listed by ferry stop, in matrix coordinates: x is the
-- centre of the pier, quay its first paved row and gangway the tile that
-- leads aboard. Passengers come ashore one tile north of the gangway.
return {
    {zone=726, x=48,  quay=411, gangway=417, name=L("piers.cinnabar_island")},
    {zone=810, x=20,  quay=148, gangway=154, name=L("piers.one_island")},
    {zone=811, x=18,  quay=55,  gangway=61,  name=L("piers.two_island")},
    {zone=812, x=121, quay=73,  gangway=79,  name=L("piers.three_island")},
    {zone=813, x=18,  quay=44,  gangway=50,  name=L("piers.four_island")},
    {zone=814, x=64,  quay=60,  gangway=66,  name=L("piers.five_island")},
    {zone=815, x=76,  quay=154, gangway=156, name=L("piers.six_island")},
    {zone=816, x=56,  quay=64,  gangway=68,  name=L("piers.seven_island")},
    {zone=817, x=15,  quay=22,  gangway=28,  name=L("piers.navel_rock")},
    {zone=818, x=16,  quay=27,  gangway=33,  name=L("piers.birth_island")},
    {zone=650, x=164, gangway=326, name=L("piers.vermilion_city")},
}
