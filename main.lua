---@diagnostic disable: param-type-mismatch
if arg[2] == "debug" then
    require("lldebugger").start()
end

local cupid = require "libraries/cupid"
local flux = require "libraries/flux"

local state = require "game/state"
local flow = require "game/flow"
local dial = require "game/dial"

local gfx = love.graphics


state.dw, state.dh = love.window.getDesktopDimensions()
love.window.setMode(0, 0)
state.px, state.py = state.dw / 2, state.dh / 2

local function reset()
    love.graphics.setDefaultFilter("nearest", "nearest")
    gfx.setBackgroundColor(love.math.colorFromBytes(22, 23, 24))
    math.randomseed(love.timer.getTime())
    state.gameTweens = flux.group()
    state.roundRequirement = 50
    state.scoreReqText = love.graphics.newText(state.font, "Score Req: 50")

    state.playing = false
    state.inRound = false
    state.dead = false
    state.closingSelector = false
    state.lastMouse = false

    state.rescore = 0
    state.score = 0
    state.scoreText = love.graphics.newText(state.font, "Score: 0")
    state.scoreTextRot = 0
    state.scoreTextColor = love.math.colorFromBytes(255, 255, 255)
    state.scoreTextRotSpeed = 0
    state.scoreTextRotTime = 0
    state.scoreTextColorTweens = {}

    state.dialAngle = 0
    state.dialx = 0
    state.dialy = 0
    state.dialDirection = 1
    state.rotating = false
    state.rotationSpeed = 0
    state.dialSlots = {{used = false, type = "plus"}, {used = false, type = "arrow"}, {used = false, type = "circle"}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = "star"}}

    state.selectorX, state.selectorY = 0, 0
    state.selectorItems = {}
    state.selectedItem = 0
    state.selectorItemx, state.selectorItemy = 0, 0
    state.selectedSlot = 1

    gfx.setFont(state.font)
end

function love.load()
    reset()
end

local function debugHitboxes()
    love.graphics.setColor(1, 0, 0)
    for _, item in ipairs(state.world:getItems()) do
        love.graphics.rectangle("line", item.x, item.y, item.w, item.h)
    end
    love.graphics.setColor(1, 1, 1)
end

local function gameUpdate(dt)
    cupid.update(dt)
    if state.inRound then
        state.gameTweens:update(dt)
        dial:update(dt)
    else
        flow:selectorUpdate(dt)
    end
    
end

function love.keypressed(key, scancode, isrepeat)
    if key == "escape" then
        love.event.quit()
    end
    if (key == "return" or "r") and state.dead then
        reset()
    end
    if key == "space" then
        if state.inRound then dial:handleSpace()
        elseif state.playing == false then state.playing = true; state.inRound = true 
        elseif state.closingSelector then flow:handleKey(key) end
    end
    if key == "right" or key == "left" then
        if state.closingSelector then flow:handleKey(key) end
    end
end

function love.update(dt)
    if state.lastMouse ~= love.mouse.isDown(1) then
        state.lastMouse = love.mouse.isDown(1)
        flow:handleMouse()
    end
    flux.update(dt)
    if state.playing then
        gameUpdate(dt)
        
    end
end

function love.draw()
    if state.playing then
        dial:draw()
        if state.inRound then 
            dial:draw()
            --draw score:
            gfx.setColor(love.math.colorFromBytes(211 + (34 * (state.score / state.roundRequirement)), 211 - (101 * (state.score / state.roundRequirement)), 211 - (54 * (state.score / state.roundRequirement)))) -- gfx.setColor(love.math.colorFromBytes(245, 110, 157))
            gfx.draw(state.scoreText, state.dw / 2, (state.dh / 2) - 350, state.scoreTextRot, 1, 1, state.scoreText:getWidth() / 2, state.scoreText:getHeight())
            gfx.draw(state.scoreReqText, state.dw / 2, (state.dh / 2) - 475, 0, 1, 1, state.scoreReqText:getWidth() / 2, state.scoreReqText:getHeight())
        else
            flow:drawSelector()
        end
    elseif state.dead == false then
        flow:drawStartMenu()
    end
    
        -- Misc:
    --debugHitboxes()
end