local state = require "game/state"
local flux = require "libraries/flux"
local cupid = require "libraries/cupid"
local dial = {}

local gfx = love.graphics

function dial:update(dt)
    state.dialx, state.dialy = state.dw / 2, state.dh / 2
    state.dialAngle = state.dialAngle + (state.rotationSpeed * dt)
    if state.dialAngle > 360 then
        state.dialAngle = state.dialAngle - 360
    end
    if state.dialAngle < 0 then
        state.dialAngle = state.dialAngle + 360
    end
    state.scoreTextRot = math.sin(state.scoreTextRotTime) * state.scoreTextRotSpeed
end

function dial:finishedSet()
  -- NEED TO DEFINE!!!!!!
end

function dial:handleScoreTween(score)
    state.scoreTextRotSpeed = math.sqrt(math.sqrt(score)) + state.scoreTextRotSpeed
    if state.scoreTextRotSpeed < 0 then state.scoreTextRotSpeed = 0 end
    state.scoreTextColorTweens["rot"] = flux.to(state, 1, {scoreTextRotSpeed = 0}):ease("cubicout")
    state.scoreTextColorTweens["time"] = flux.to(state, 1, {scoreTextRotTime = state.scoreTextRotTime + (2 * score)}):ease("cubicout")
end

function dial:score(slot)
    local scoreChange = 0
    while 67 == 67 do
        if slot == 11 then
            scoreChange = 11
            state.score = state.score + scoreChange
            self:handleScoreTween(scoreChange)
            self:finishedSet()
            return
        end
        if state.dialSlots[slot].type == "plus" then
            scoreChange = slot
            state.score = state.score + scoreChange
            self:handleScoreTween(scoreChange)
            cupid.after(0.15, function () state.score = state.score + scoreChange; self:handleScoreTween(scoreChange); state.scoreSound:seek(0, "seconds"); state.scoreSound:play() end)
            break
        end
        scoreChange = slot
        state.score = state.score + scoreChange
        self:handleScoreTween(scoreChange)
        break
    end
    state.scoreText:set("Score: " .. tostring(state.score))
    


end

function dial:handleSpace()
    if not state.rotating then
        state.rotating = true
        state.dialDirection = -1
        state.dialTween = flux.to(state, .4, {rotationSpeed = 120 * state.dialDirection}):ease("sinein")
    else
        local slot = ((math.floor((-((state.dialAngle - 360/11) % 360) / (360/11)) + 0.5) - 1) % 11) + 1
        if slot % 1 > 0.5 then slot = math.ceil(slot) else slot = math.floor(slot) end
        if not (slot > 11 or slot < 1) then 
            if state.dialSlots[slot].used == false then
                state.scoreSound:seek(0, "seconds")
                state.scoreSound:play()
                state.dialSlots[slot].used = true
                dial:score(slot)
                state.dialDirection = -1 * state.dialDirection
                state.dialTween = flux.to(state, .4, {rotationSpeed = 120 * state.dialDirection})
            end
        end 
        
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
        if type ~= nil and state.dialSlots[i].used == false then
            if type == "star" then
                --draw the star for 11
                local x, y = math.floor(math.cos(math.rad(state.dialAngle + ((360 / 11) * (i - 1)) - 90)) * 207 + state.dialx + 0.5), math.floor(math.sin(math.rad(state.dialAngle + ((360 / 11) * (i - 1)) - 90)) * 207 + state.dialy + 0.5)
                gfx.draw(state.starImg, x, y, math.atan2(state.dialy - y, state.dialx - x) - math.rad(90), 0.14, 0.14, state.starImg:getWidth() / 2, state.starImg:getHeight() / 2)
            elseif type == "plus" then
                local x, y = math.floor(math.cos(math.rad(state.dialAngle + ((360 / 11) * (i - 1)) - 90)) * 207 + state.dialx + 0.5), math.floor(math.sin(math.rad(state.dialAngle + ((360 / 11) * (i - 1)) - 90)) * 207 + state.dialy + 0.5)
                gfx.draw(state.plusImg, x, y, math.atan2(state.dialy - y, state.dialx - x) - math.rad(90), 0.14, 0.14, state.plusImg:getWidth() / 2, state.plusImg:getHeight() / 2)
            end
        end
    end
end

function dial:drawNumbers()
    local radius = 200
    gfx.setColor(love.math.colorFromBytes(211, 211, 211))
    for i = 0, 10 do
        if state.dialSlots[i + 1].used == false then
            local number = gfx.newText(state.font, tostring(i + 1))
            local x, y = math.floor(math.cos(math.rad(state.dialAngle + ((360 / 11) * i) - 90)) * radius + state.dialx + 0.5), math.floor(math.sin(math.rad(state.dialAngle + ((360 / 11) * i) - 90)) * radius + state.dialy + 0.5)
            if i == 10 then
                gfx.setColor(love.math.colorFromBytes(245, 110, 157))
            end
            gfx.draw(number, x, y, math.atan2(state.dialy - y, state.dialx - x) - math.rad(90), 1, 1, number:getWidth() / 2, number:getHeight() / 2)
        end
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