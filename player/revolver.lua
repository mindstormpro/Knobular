local state = require("game/state")
local bullet = require("entities/bullets/bullet")

local lg = love.graphics
local revolver = {}

function revolver.updateAimDir(dt)
    local dx, dy = love.mouse.getPosition()
    local targetDir = math.atan2(dy - state.py, dx - state.px)

    local diff = (targetDir - state.reviDir + math.pi) % (2 * math.pi) - math.pi

    local springForce = state.stiffness * diff
    local dampingForce = -state.damping * state.angleVel
    local accel = springForce + dampingForce

    state.angleVel = state.angleVel + accel * dt
    state.reviDir = state.reviDir + state.angleVel * dt

    local normalizedDir = (state.reviDir + math.pi) % (2 * math.pi) - math.pi
    if math.deg(normalizedDir) < -89.5 or math.deg(normalizedDir) > 89.5 then
        state.reviFlipped = -1
    else
        state.reviFlipped = 1
    end
end

local function runBulletAction()
    local currBullet = state.cyl[state.cylPoz]

    if currBullet == nil then
        state.reviFrameTimer = state.reviFrameDelay * 2
        state.reviAnimPoz = state.reviAnimPoz + 1
    else
        bullet.spawn(currBullet)
    end
end

function revolver.updateAnim(dt)
    state.cylAnimTimer = state.cylAnimTimer - dt
    if state.cylAnimTimer < 0 then
        state.cylAnimTimer = 0.075
        if state.cylFrame == 1 then
            state.cylFrame = 2
        else
            state.cylFrame = 1
        end
    end

    if not state.reviAnimPause then
        state.reviFrameTimer = state.reviFrameTimer - dt
        state.cylTurnTimer = state.cylTurnTimer - dt
        state.cylDir.a = math.min(0, state.cylDir.a + (dt * 300))
        if state.cylTurnTimer < 0 then
            state.cylTurnTimer = 0
        end
        if state.reviFrameTimer < 0 then
            state.reviFrameTimer = state.reviFrameDelay
            state.reviAnimPoz = state.reviAnimPoz + 1

            if state.reviAnimPoz == 3 then
                state.cylTurnTimer = state.reviFrameDelay * 2
            end
            -- frame 2 = shoot frame, spawn the bullet exactly once per trigger pull
            if state.reviAnimPoz == 2 and not state.hasFiredThisAnim then
                runBulletAction()
                state.cyl[state.cylPoz] = nil
                state.shotsLeft = state.shotsLeft - 1
                if state.shotsLeft > 0 then
                    state.cylDir.r = state.cylDir.r + 60
                    state.cylDir.a = -60
                else
                    for i = 1, 6 do
                        state.cyl[i] = state.fullCyl[i]
                    end
                    state.cylPoz = state.rng:random(1, 6)
                    state.shotsLeft = 6
                    local targetBaseAngle = (state.cylPoz - 1) * 60
                    local diff = (targetBaseAngle - (state.cylDir.r % 360)) % 360
                    local targetRotation = state.cylDir.r + diff + 3600
                    state.gameTweens:to(state.cylDir, 1, {r = targetRotation}):ease("quintinout"):oncomplete(function()
                        state.reviCanShoot = true
                    end)
                    state.cylPoz = state.cylPoz - 1
                    state.reviCanShoot = false
                end

                state.hasFiredThisAnim = true
                state.cylPoz = state.cylPoz + 1

                if state.cylPoz > 6 then
                    state.cylPoz = 1
                end
            end

            if state.reviAnimPoz > 4 then
                state.reviAnimPoz = 1
                state.reviAnimPause = true
            end
        end
    end
end

function revolver.draw()
    lg.push()
    lg.translate(state.dw / 2 + 595, state.dh / 2 + 300)
    lg.rotate(math.rad(state.cylDir.r + state.cylDir.a + state.shopCylOffset.rot))
    lg.drawLayer(state.playerAnimImg["cylinder"], state.cylFrame, 0, 0, math.rad(30), nil, nil, 80, 80)
    for i = 1, 6 do
        if not (state.cyl[i] == nil) then
            lg.draw(state.bulletImgArr[state.cyl[i]], -0.5, -50, nil, nil, nil, 12.5, 12.5)
        end
        lg.rotate(math.rad(-60))
    end
    lg.pop()
end

function revolver.tryFire()
    
    state.reviAnimPause = false
    state.hasFiredThisAnim = false
end

return revolver