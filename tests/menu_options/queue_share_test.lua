-- Queue3 (A 2026-12-12): queue lines shared over IPC; the character the others assist
-- shows their Now/Holding under their names.
local checks = 0
local function check(v, label) checks = checks + 1; assert(v, label) end
local QS = dofile('cylibs/trust/queue_share.lua')

local function client(name, assist)
    local c = { name = name, assist = assist, sent = {}, now = 0, mode = 'All',
        lines = { 'Now: Cure IV > Myrr (3s)', 'Next: Protect', 'Holding: silenced' } }
    c.share = QS.new({
        send = function(text) c.sent[#c.sent + 1] = text end,
        name = function() return c.name end,
        assist = function() return c.assist end,
        lines = function() return c.lines end,
        clock = function() return c.now end,
        can_send = function() return c.mode == 'All' or c.mode == 'Send' end,
        can_receive = function() return c.mode == 'All' or c.mode == 'Receive' end })
    return c
end
local cioara, myrr, clair = client('Cioara', 'Cioara'), client('Myrr', 'Cioara'), client('Clairvaux', 'Cioara')

-- Sending: first tick sends; seconds left out; unchanged lines wait for the heartbeat.
myrr.share:tick()
check(#myrr.sent == 1 and myrr.sent[1] == 'Myrr trustq1\nCioara\nNow: Cure IV > Myrr\nNext: Protect\nHolding: silenced', myrr.sent[1])
-- IpcRelay reads "<name> <type> ...": name first, type token unknown to it.
check(myrr.sent[1]:match('^(%S+)%s') == 'Myrr' and myrr.sent[1]:match('^%S+%s(%S+)') == 'trustq1', 'IpcRelay-shaped')
myrr.lines[1] = 'Now: Cure IV > Myrr (4s)'; myrr.now = 0.6; myrr.share:tick()
check(#myrr.sent == 1, 'running seconds alone do not resend')
myrr.now = 1.2; myrr.lines[3] = nil; myrr.share:tick()
check(#myrr.sent == 2, 'a change sends')
myrr.now = 1.2 + QS.Heartbeat + 0.1; myrr.share:tick()
check(#myrr.sent == 3 and myrr.sent[3] == myrr.sent[2], 'heartbeat resends unchanged lines')
myrr.mode = 'Receive'; myrr.now = 20; myrr.share:tick()
check(#myrr.sent == 3, 'IpcMode Receive sends nothing')
myrr.mode = 'All'

-- Receiving: Cioara hears Myrr, who assists her -> party view.
check(not cioara.share:is_leader(), 'no followers yet')
check(cioara.share:receive(myrr.sent[1]) == true, 'queue message handled')
check(cioara.share:receive('Myrr mob_update 1 2 3') == false, 'other IPC left alone')
check(cioara.share:is_leader() and cioara.share:followers()[1] == 'Myrr', 'leader')
check(cioara.share:receive('Cioara trustq1\nCioara\nNow: x') == true and cioara.share.peers.Cioara == nil, 'own echo ignored')
cioara.now = 1; clair.share:tick(); cioara.share:receive(clair.sent[1])
local rows = cioara.share:rows({ 'Now: Dia > Crab', 'Next: Haste' })
check(table.concat(rows, '|') == 'Cioara|Now: Dia > Crab|Next: Haste|Clairvaux|Now: Cure IV > Myrr|Holding: silenced|Myrr|Now: Cure IV > Myrr|Holding: silenced',
    table.concat(rows, '|'))

-- Not assisted -> own rows only (Myrr hears Cioara, who assists herself).
cioara.share:tick(); myrr.share:receive(cioara.sent[1])
check(not myrr.share:is_leader() and myrr.share:rows({ 'Now: -' })[1] == 'Now: -' and #myrr.share:rows({ 'Now: -' }) == 1, 'follower shows only its own')

-- Stale -> "(no update)" and no longer counts as a follower; Forget drops it.
cioara.now = 1 + QS.Stale + 0.5
cioara.share:receive(clair.sent[1])    -- Clairvaux fresh again, Myrr (heard at 0) stale
rows = cioara.share:rows({ 'Now: -' })
check(table.concat(rows, '|') == 'Cioara|Now: -|Clairvaux|Now: Cure IV > Myrr|Holding: silenced|Myrr (no update)', table.concat(rows, '|'))
check(#cioara.share:followers() == 1, 'stale follower not counted')
cioara.now = QS.Forget + 1
check(cioara.share.peers.Myrr ~= nil and #cioara.share:blocks() == 1 and cioara.share.peers.Myrr == nil, 'forgotten')

-- Bye removes at once; Receive-blocked mode ignores.
cioara.share:receive('Clairvaux trustq1bye')
check(cioara.share.peers.Clairvaux == nil and not cioara.share:is_leader(), 'bye')
cioara.mode = 'Send'
check(cioara.share:receive(myrr.sent[1]) == false and cioara.share.peers.Myrr == nil, 'IpcMode Send receives nothing')
cioara.mode = 'All'
cioara.share:close(); check(cioara.sent[#cioara.sent] == 'Cioara trustq1bye', 'close sends bye')

-- A follower whose assist target changes away stops counting at its next message.
cioara.share:receive(myrr.sent[1]); myrr.assist = 'Clairvaux'; myrr.now = 99; myrr.share:tick()
cioara.share:receive(myrr.sent[#myrr.sent])
check(not cioara.share:is_leader(), 'assist moved away')

-- Queue5: full party view keeps every row; compact keeps Now and Holding.
local leader, f = client('Cioara', 'Cioara'), client('Myrr', 'Cioara')
f.lines = { 'Now: Haste > Cioara (2s)', 'Holding for Skillchain: Predator Claws', 'Next: Protect', 'Last: Dia > Crab (Done)' }
f.share:tick(); leader.share:receive(f.sent[1])
check(table.concat(leader.share:rows({ 'Now: -' }), '|') == 'Cioara|Now: -|Myrr|Now: Haste > Cioara|Holding for Skillchain: Predator Claws', 'compact keeps the Skillchain hold')
check(table.concat(leader.share:rows({ 'Now: -' }, true), '|') == 'Cioara|Now: -|Myrr|Now: Haste > Cioara|Holding for Skillchain: Predator Claws|Next: Protect|Last: Dia > Crab (Done)', 'full keeps every row')
print('queue_share_test: '..checks..' checks passed')
