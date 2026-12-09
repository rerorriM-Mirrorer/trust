---------------------------
-- Fork addition (Siphon1): //trust siphon, the button that replaces A's //siphon (SmartSiphon).
--   //trust siphon                 -> run Elemental Siphon now (best spirit, then release it)
--   //trust siphon status          -> running stage and the timing tunables
--   //trust siphon cancel          -> stop a running siphon (commands already sent can't be recalled)
--   //trust siphon settle <s>      -> wait after the spirit appears before Siphon (default 1.5)
--   //trust siphon retry <s>       -> wait for a Siphon result before sending it again (default 1.2)
-- Loaded by Trust.lua get_job_commands for SMN; the command word is 'siphon'.
local TrustCommands = require('cylibs/trust/commands/trust_commands')
local ElementalSiphonAction = require('cylibs/actions/elemental_siphon')

local SummonerTrustCommands = setmetatable({}, {__index = TrustCommands })
SummonerTrustCommands.__index = SummonerTrustCommands
SummonerTrustCommands.__class = "SummonerTrustCommands"

function SummonerTrustCommands.new(trust, action_queue)
    local self = setmetatable(TrustCommands.new(), SummonerTrustCommands)

    self.trust = trust
    self.action_queue = action_queue

    self:add_command('default', self.handle_siphon, 'Elemental Siphon now with the best spirit')
    self:add_command('status', self.handle_status, 'Show the running siphon stage and timings')
    self:add_command('cancel', self.handle_cancel, 'Stop a running siphon')
    self:add_command('settle', self.handle_settle, 'Seconds after the spirit appears before Siphon', L{ '<seconds>' })
    self:add_command('retry', self.handle_retry, 'Seconds without a result before sending Siphon again', L{ '<seconds>' })

    return self
end

function SummonerTrustCommands:get_command_name()
    return 'siphon'
end

function SummonerTrustCommands:get_localized_command_name()
    return 'Siphon'
end

function SummonerTrustCommands:get_job()
    return self.trust:get_job()
end

function SummonerTrustCommands:handle_siphon(word)
    -- 'default' also receives unknown words; anything other than nothing is a typo.
    if word ~= nil and word ~= 'default' then
        return false, 'Usage: //trust siphon [status|cancel|settle <seconds>|retry <seconds>]'
    end
    if not self.trust.start_siphon then
        return false, 'Elemental Siphon needs Summoner as main job.'
    end
    return self.trust:start_siphon(true)
end

function SummonerTrustCommands:handle_status()
    local running = self.trust.is_siphoning and self.trust:is_siphoning() and self.trust.siphon_action
    return true, string.format('Siphon: %s | settle %.1f s, retry %.1f s, release spirit %s | Auto Siphon MP %s, Auto Restore Mana %s',
        running and ('running ('..running:stage_name()..')') or 'idle',
        ElementalSiphonAction.SettleSeconds, ElementalSiphonAction.RetrySeconds,
        ElementalSiphonAction.ReleaseSpirit and 'on' or 'off',
        state.AutoSiphonMode and state.AutoSiphonMode.value or '?',
        state.AutoRestoreManaMode and state.AutoRestoreManaMode.value or '?')
end

function SummonerTrustCommands:handle_cancel()
    local running = self.trust.is_siphoning and self.trust:is_siphoning() and self.trust.siphon_action
    if not running then return true, 'No siphon is running.' end
    running:finish(false, 'Cancelled.')
    return true, nil
end

local function seconds(value, low, high)
    local n = tonumber(value)
    if n == nil then return nil end
    return math.max(low, math.min(high, n))
end

function SummonerTrustCommands:handle_settle(_, value)
    local n = seconds(value, 0, 5)
    if not n then return false, 'Usage: //trust siphon settle <0-5 seconds>' end
    ElementalSiphonAction.SettleSeconds = n
    return true, string.format('Siphon settle: %.1f s (until reload).', n)
end

function SummonerTrustCommands:handle_retry(_, value)
    local n = seconds(value, 0.5, 5)
    if not n then return false, 'Usage: //trust siphon retry <0.5-5 seconds>' end
    ElementalSiphonAction.RetrySeconds = n
    return true, string.format('Siphon retry: %.1f s (until reload).', n)
end

return SummonerTrustCommands
