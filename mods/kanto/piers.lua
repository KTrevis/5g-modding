-- Every ferry pier belongs to its town or island map, so the crossing is the
-- only transition. Listed by ferry stop, in matrix coordinates: x is the
-- centre of the pier, quay its first paved row and gangway the tile that
-- leads aboard. Passengers come ashore one tile north of the gangway.
return {
    {zone=726, x=48,  quay=411, gangway=417, name="Cinnabar Island"},
    {zone=810, x=20,  quay=148, gangway=154, name="One Island"},
    {zone=811, x=18,  quay=55,  gangway=61,  name="Two Island"},
    {zone=812, x=121, quay=73,  gangway=79,  name="Three Island"},
    {zone=813, x=18,  quay=44,  gangway=50,  name="Four Island"},
    {zone=814, x=64,  quay=60,  gangway=66,  name="Five Island"},
    {zone=815, x=76,  quay=154, gangway=156, name="Six Island"},
    {zone=816, x=56,  quay=64,  gangway=68,  name="Seven Island"},
    {zone=817, x=15,  quay=22,  gangway=28,  name="Navel Rock"},
    {zone=818, x=16,  quay=27,  gangway=33,  name="Birth Island"},
    {zone=650, x=164, gangway=326, name="Vermilion City"},
}
