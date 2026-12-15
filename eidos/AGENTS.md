## Lua SDK

- Every extension to the public Lua SDK must include matching LuaLS definitions in `sdk/lua/types/` in the same change.
- Document parameters, return values, optional fields, events, and callbacks as applicable. Include units and runtime constraints that LuaLS cannot express.
- For generated definitions, update the source used by `tools/apigen.py`, regenerate the files, and run `python3 tools/apigen.py --check`.
- Check a representative mod with LuaLS. Verify that valid calls pass and incorrect argument types produce diagnostics.
