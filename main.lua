---@diagnostic disable: param-type-mismatch
if arg[2] == "debug" then
    require("lldebugger").start()
end

local cupid = require "libraries/cupid"
local bump = require "libraries/bump"
local flux = require "libraries/flux"

local state = require "game/state"
local gameflow = require "game/gameflow"

local dial = require "game/dial"
local gfx = love.graphics


state.dw, state.dh = love.window.getDesktopDimensions()
love.window.setMode(0, 0)
state.px, state.py = state.dw / 2, state.dh / 2

local inTitle = true

local function reset()
    love.graphics.setDefaultFilter("nearest", "nearest")
    gfx.setBackgroundColor(love.math.colorFromBytes(22, 23, 24))

    state.gameTweens = flux.group()
    state.playing = true
    state.dead = false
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
    state.gameTweens:update(dt)
end

function love.keypressed(key, scancode, isrepeat)
    if key == "escape" then
        love.event.quit()
    end
    if key == "return" and state.dead then
        reset()
    end
    if key == "space" and state.playing then
        dial:handleSpace()
    end
end

function love.mousepressed(x, y, button, istouch, presses)

end

function love.update(dt)
    flux.update(dt)
    if state.playing then
        gameUpdate(dt)
        dial:update(dt)
    end
end

function love.draw()
    dial:draw()
    --draw score:
    gfx.setColor(love.math.colorFromBytes(211 + (34 * (state.score / state.roundRequirement)), 211 - (101 * (state.score / state.roundRequirement)), 211 - (54 * (state.score / state.roundRequirement)))) -- gfx.setColor(love.math.colorFromBytes(245, 110, 157))
    gfx.draw(state.scoreText, state.dw / 2, (state.dh / 2) - 350, state.scoreTextRot, 1, 1, state.scoreText:getWidth() / 2, state.scoreText:getHeight())
    -- Misc:
    --debugHitboxes()
end