---@diagnostic disable: param-type-mismatch
if arg[2] == "debug" then
    require("lldebugger").start()
end

local bump = require "libraries/bump"
local flux = require "libraries/flux"

local title = require "game/title"
local state = require "game/state"
local gameflow = require "game/gameflow"

local lg = love.graphics


state.dw, state.dh = love.window.getDesktopDimensions()
love.window.setMode(0, 0)
state.px, state.py = state.dw / 2, state.dh / 2

local inTitle = true

local function reset()
    love.graphics.setDefaultFilter("nearest", "nearest")
    lg.setBackgroundColor({1, 1, 1})

    state.gameTweens = flux.group()
    state.playing = true
    state.dead = false
end

function love.load()
    title.load(state.dw, state.dh)
end

local function debugHitboxes()
    love.graphics.setColor(1, 0, 0)
    for _, item in ipairs(state.world:getItems()) do
        love.graphics.rectangle("line", item.x, item.y, item.w, item.h)
    end
    love.graphics.setColor(1, 1, 1)
end

local function gameUpdate(dt)
    state.gameTweens:update(dt)
end

function love.keypressed(key, scancode, isrepeat)
    if key == "escape" then
        love.event.quit()
    end
    if key == "return" and state.dead then
        reset()
    end
end

function love.mousepressed(x, y, button, istouch, presses)
    if inTitle then
        if title.mousepressed(x, y, button) then
            inTitle = false
            reset()
        end
        return
    end
end

function love.update(dt)
    if inTitle then
        title.update(dt)
        return
    end
    flux.update(dt)
    if state.playing then
        gameUpdate(dt)
    else
        gameflow.updateIdleAnim(dt)
    end
end

function love.draw()
    if inTitle then
        title.draw()
        return
    end
    -- Misc
    --debugHitboxes()
end