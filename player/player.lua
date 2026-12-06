local state = require("game/state")
local player = {}

function player.collisionFilter(item, other)
    if other.name == "pyramidLaser" then
        state.health = state.health - 1
        state.safeTimer = state.safeDelay
        require("game/gameflow").checkDeath()
        return "cross"
    end
    if not (other.name == "cat" or other.name == "pyramid") then
        return "slide"
    end
    return "cross"
end

function player.update(dt)
    local targX, targY = state.px, state.py
    if love.keyboard.isDown("w") then
        targY = state.py - (state.playerSpeed * dt)
    end
    if love.keyboard.isDown("s") then
        targY = state.py + (state.playerSpeed * dt)
    end
    if love.keyboard.isDown("d") then
        targX = state.px + (state.playerSpeed * dt)
    end
    if love.keyboard.isDown("a") then
        targX = state.px - (state.playerSpeed * dt)
    end
    local px, py = state.world:move(
        state.player,
        (targX + state.downsize) - (16 * state.scale),
        (targY + state.downsize) - (16 * state.scale),
        player.collisionFilter
    )
    px, py = px - state.downsize, py - state.downsize
    state.player.x, state.player.y = px + state.downsize, py + state.downsize
    state.px, state.py = px + (16 * state.scale), py + (16 * state.scale)
end

function player.updateSafety(dt)
    if state.safeTimer > 0 then
        state.safeTimer = state.safeTimer - dt
        if state.safeTimer <= 0 then
            state.safeTimer = 0
        end
    end
end

function player.drawHealth()
    local lg = love.graphics
    for i = 1, state.health do
        lg.drawLayer(state.uiImg["heart"], state.heartFrame, (64 * i) - 45, 15, nil, 0.75, 0.75)
    end
end

function player.updateAnim(dt)
    state.heartAnimTimer = state.heartAnimTimer - dt
    if state.heartAnimTimer < 0 then
        state.heartAnimTimer = 0.075
        if state.heartFrame == 1 then
            state.heartFrame = 2
        else
            state.heartFrame = 1
        end
    end
end

function player.teleportTo(x, y)
    state.px, state.py = state.world:move(state.player, 
        (x + state.downsize) - (16 * state.scale),
        (y + state.downsize) - (16 * state.scale),
        function (item, other) if other.name ~= "wall"then return "cross" else return "slide" end end)
    state.player.x = state.px - (16 * state.scale) + state.downsize
    state.player.y = state.py - (16 * state.scale) + state.downsize
    state.world:update(state.player, state.player.x, state.player.y)
end

return player