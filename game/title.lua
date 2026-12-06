local title = {}

local titleImg, btn = {}, {}
local btnTimer, btnFrame = 0, 1
local btnInterval = 0.15

local BTN_SCALE = 0.8

local spinTime = 0
local spinAngle = 0
local spinVel = 0
local spinTarget = 0
local spinTargetTimer = 0
local spinTargetInterval = 1
local MAX_ANGLE = 0.6

function title.load(dw, dh)
    titleImg = love.graphics.newImage("assets/ui/title/text.png")
    btn[1] = love.graphics.newImage("assets/ui/title/button/01.png")
    btn[2] = love.graphics.newImage("assets/ui/title/button/02.png")

    title.dw, title.dh = dw, dh
    title.bw = btn[1]:getWidth() * BTN_SCALE
    title.bh = btn[1]:getHeight() * BTN_SCALE
    title.bx = dw / 2 - title.bw / 2
    title.by = dh * 0.62 - title.bh / 2

    spinTarget = (math.random() * 2 - 1) * MAX_ANGLE
end

function title.update(dt)
    btnTimer = btnTimer + dt
    if btnTimer >= btnInterval then
        btnTimer = btnTimer - btnInterval
        btnFrame = btnFrame == 1 and 2 or 1
    end

    spinTargetTimer = spinTargetTimer + dt
    if spinTargetTimer >= spinTargetInterval then
        spinTargetTimer = spinTargetTimer - spinTargetInterval
        spinTarget = (math.random() * 2 - 1) * MAX_ANGLE
    end

    local stiffness = 3.0
    local damping = 0.85
    spinVel = spinVel + (spinTarget - spinAngle) * stiffness * dt
    spinVel = spinVel * (1 - damping * dt * 10)
    spinAngle = spinAngle + spinVel * dt
end

function title.draw()
    local lg = love.graphics
    lg.setBackgroundColor(1, 1, 1)
    lg.setColor(1, 1, 1)

    local tw = titleImg:getWidth()
    local th = titleImg:getHeight()
    local tscale = math.min(title.dw * 0.7 / tw, 1)
    lg.draw(titleImg, title.dw / 2, title.dh * 0.3, spinAngle, tscale, tscale, tw / 2, th / 2)

    lg.draw(btn[btnFrame], title.bx, title.by, 0, BTN_SCALE, BTN_SCALE)
end

function title.mousepressed(x, y, button)
    if button == 1 then
        if x >= title.bx and x <= title.bx + title.bw and
           y >= title.by and y <= title.by + title.bh then
            return true
        end
    end
    return false
end

return title
