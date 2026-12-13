---------------------------
-- Fork (Move5, A 2026-12-13): after you move a character with the stick, Trust stops
-- queueing its own movement (queue.movement_suspended) until a follow request, Start or
-- Act. On the leader no follow request ever comes, so combat positioning stayed off.
-- Now, while engaged and running (Active/Act), once the character has stood still for
-- ResumeSeconds, combat positioning comes back on its own. Following is not resumed
-- (follower.manual_pause is left alone), so a spot you chose by hand out of battle stays.
-- Toggle: Movement menu "Resume positioning after stick" (movement.resume_positioning).
-- @class module
-- @name resume_positioning

local M = {}

-- Tunables (E6)
M.ResumeSeconds = 2    -- s standing still (engaged) before positioning resumes
M.StillYalms = 0.3     -- yalms; moving more than this restarts the wait

M.anchor = nil
M.last = nil           -- last resume note, for //trust queue status

---
-- options: enabled(), engaged(), position() -> {x, y} or nil, clock()
-- Returns true when it lifted the stick gate.
--
function M.tick(queue, options)
    if not queue or not queue.movement_suspended or queue.parked
            or (queue.control_state ~= 'Active' and queue.control_state ~= 'Act')
            or not options.enabled() or not options.engaged() then
        M.anchor = nil
        return false
    end
    local pos = options.position()
    if not pos then M.anchor = nil; return false end
    local now = options.clock()
    local a = M.anchor
    if not a or math.sqrt((pos[1] - a.x) ^ 2 + (pos[2] - a.y) ^ 2) > M.StillYalms then
        M.anchor = { x = pos[1], y = pos[2], at = now }
        return false
    end
    if now - a.at >= M.ResumeSeconds then
        queue.movement_suspended = false
        M.anchor = nil
        M.last = 'combat positioning resumed after the stick'
        return true
    end
    return false
end

return M
