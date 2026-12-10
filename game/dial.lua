local state = require "game/state"
local flux = require "libraries/flux"
local dial = {}

local gfx = love.graphics

function dial:update(dt)
    state.dialx, state.dialy = state.dw / 2, state.dh / 2
    state.dialAngle = state.dialAngle + (state.rotationSpeed * dt)
    if state.dialAngle > 360 then
        state.dialAngle = state.dialAngle - 360
    end
end

function dial:handleSpace()
    if not state.rotating then
        state.rotating = true
        state.dialTween = flux.to(state, .4, {rotationSpeed = 120}):ease("sinein")
    else
        state.dialDirection = -1 * state.dialDirection
        state.dialTween = flux.to(state, .4, {rotationSpeed = 120 * state.dialDirection})
    end
end

function dial:drawBase()
    gfx.setLineWidth(7)
    gfx.setColor(love.math.colorFromBytes(18, 18, 18))
    gfx.circle("fill", state.dialx, state.dialy, 256)
    gfx.setColor(love.math.colorFromBytes(211, 211, 211))
    gfx.circle("line", state.dialx, state.dialy, 256)
    gfx.setColor(love.math.colorFromBytes(20, 23, 25))
    gfx.circle("fill", state.dialx, state.dialy, 160)
    gfx.setColor(love.math.colorFromBytes(211, 211, 211))
    gfx.circle("line", state.dialx, state.dialy, 160)
end

function dial:drawShapes() 
    gfx.setColor(1, 1, 1) --reset the color, otherwise image could appear dull (not good)
    for i = 1, 11 do
        local type = state.dialSlots[i].type
        if type ~= nil then
            if type == "star" then
                --draw the star for 11
                local x, y = math.floor(math.cos(math.rad(state.dialAngle + ((360 / 11) * (i - 1)) - 90)) * 215 + state.dialx + 0.5), math.floor(math.sin(math.rad(state.dialAngle + ((360 / 11) * (i - 1)) - 90)) * 215 + state.dialy + 0.5)
                gfx.draw(state.starImg, x, y, math.atan2(state.dialy - y, state.dialx - x) - math.rad(90), 0.14, 0.14, state.starImg:getWidth() / 2, state.starImg:getHeight() / 2)
            end
        end
    end
end

function dial:drawNumbers()
    local radius = 200
    gfx.setColor(love.math.colorFromBytes(211, 211, 211))
    for i = 0, 10 do
        local number = gfx.newText(state.font, tostring(i + 1))
        local x, y = math.floor(math.cos(math.rad(state.dialAngle + ((360 / 11) * i) - 90)) * radius + state.dialx + 0.5), math.floor(math.sin(math.rad(state.dialAngle + ((360 / 11) * i) - 90)) * radius + state.dialy + 0.5)
        if i == 10 then
            gfx.setColor(love.math.colorFromBytes(245, 110, 157))
        end
        gfx.draw(number, x, y, math.atan2(state.dialy - y, state.dialx - x) - math.rad(90), 1, 1, number:getWidth() / 2, number:getHeight() / 2)
    end
end

function dial:draw()
    self:drawBase()
    self:drawShapes()
    self:drawNumbers()
    gfx.setLineWidth(4)
    gfx.setColor(love.math.colorFromBytes(211, 211, 211))
    gfx.polygon("fill", state.dialx, state.dialy - 280, state.dialx - 30, state.dialy - 310, state.dialx + 30, state.dialy - 310)
    gfx.setColor(love.math.colorFromBytes(245, 110, 157))
    gfx.polygon("line", state.dialx, state.dialy - 280, state.dialx - 30, state.dialy - 310, state.dialx + 30, state.dialy - 310)
end

return dial