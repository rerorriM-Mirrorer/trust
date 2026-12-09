-- Fork (Chain1): offline test environment for party skillchains (ported from Boom tests/sc_env.lua).
-- Run from the Trust folder with Lua 5.1 (skills.lua has an escape LuaJIT rejects):
--   lua5.1 tests/chain/planner_test.lua
-- Windower's sets/lists need Windower's patched parser, so these stand-ins provide only
-- what skills.lua/skillchain_util.lua use at load time.
local env = {}

function env.install_windower_stubs()
    package.loaded['sets'] = package.loaded['sets'] or (function()
        S = function(t) local s = {}; for _, v in ipairs(t or {}) do s[v] = true end; return s end
        return {}
    end)()
    package.loaded['lists'] = package.loaded['lists'] or (function()
        L = function(t) return t or {} end
        return {}
    end)()
end

function env.setup()
    package.path = './?.lua;./tests/chain/?.lua;' .. package.path
    env.install_windower_stubs()
    local data, err = require('cylibs/trust/chain/chain_data').load()
    assert(data, err)
    return data
end

return env
