local Event = require('cylibs/events/Luvent')

local Render = {}
Render.__index = Render

function Render:onPrerender()
    return self.prerender
end

-- Number of frames rendered since Trust loaded (Flash1).
function Render:getFrame()
    return self.frame or 0
end

function Render.new()
    local self = setmetatable({}, Render)

    self.events = {}
    self.prerender = Event.newEvent()
    -- Fork (Flash1): counts rendered frames. Bumped before any prerender action runs,
    -- so every action in one frame sees the same number.
    self.frame = 0

    self.events.prerender = windower.register_event('prerender', function()
        self.frame = self.frame + 1
        self:onPrerender():trigger()
    end)

    return self
end

function Render:destroy()
    if self.events then
        for _,event in pairs(self.events) do
            windower.unregister_event(event)
        end
    end
    self:onPrerender():removeAllActions()
end

function Render.shared()
    if renderer == nil then
        renderer = Render.new()
    end
    return renderer
end

return Render