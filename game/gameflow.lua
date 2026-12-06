local state = require("game/state")
local flux = require("libraries/flux")
local cat  = require("entities/enemies/cat")
local pyramid  = require("entities/enemies/pyramid")
local lg = love.graphics

local gameflow = {}

function gameflow.checkDeath()
    if state.health < 1 then
        state.dead = true
        state.playing = false
        state.deathMenu.x, state.deathMenu.y = state.dw / 2, -1000
        flux.to(state.deathMenu, 1, {y = 100}):ease("elasticout")
    end
end

function gameflow.openShop()
    state.isShopOpen = true
    state.shopUsed = true
    for i = 1, 6 do
        state.cyl[i] = state.fullCyl[i]
    end
    
    state.shopCylOffset = {rot = 0, targ = 0, poz = 0}

    state.shop.x, state.shop.y = state.dw / 2, -1000
    local tempCards = {}
    for _, name in ipairs(state.bulletTypes) do
        table.insert(tempCards, {name = name, img = state.shopCards[name]})
    end
    for i = #tempCards, 3, -1 do
        table.remove(tempCards, state.rng:random(1, #tempCards))
    end
    state.shop.current = {
        tempCards[1],
        {name = "reg", img = state.shopCards["reg"]},
        tempCards[2]
    }
    flux.to(state.shop, 1, {y = -300}):ease("elasticout")
end


function gameflow.updateIdleAnim(dt)
    if state.dead == true then
        state.deathFrameTimer = state.deathFrameTimer - dt
        if state.deathFrameTimer < 0 then
            state.deathFrameTimer = 0.1
            if state.deathFrame == 1 then
                state.deathFrame = 2
            else
                state.deathFrame = 1
            end
        end
    elseif state.isShopOpen then
        state.shopTimer = state.shopTimer - dt
        if state.shopTimer < 0 then
            state.shopTimer = 0.1
            if state.shopFrame == 1 then
                state.shopFrame = 2
            else
                state.shopFrame = 1
            end
        end
    end
end

function gameflow.newWave()
    local temp = state.rng:random(1, 2)
    state.catSpeed = state.catSpeed^1.01
    if temp == 1 then
        if state.wave > 0 then
            cat.new(-275 + (state.dw / 2), -275 + (state.dh / 2), 400) end
        if state.wave > 1 then
            cat.new(275 + (state.dw / 2), -275 + (state.dh / 2), 400) end
        if state.wave > 2 then
            cat.new(275 + (state.dw / 2), 275 + (state.dh / 2), 400) end
        if state.wave > 3 then
            cat.new(-275 + (state.dw / 2), 275 + (state.dh / 2), 400) end
    elseif temp == 2 then
        if state.wave > 0 then
            cat.new((state.dw / 2), -275 + (state.dh / 2), 400) end
        if state.wave > 1 then
            cat.new(275 + (state.dw / 2), (state.dh / 2), 400) end
        if state.wave > 2 then
            cat.new((state.dw / 2), 275 + (state.dh / 2), 400) end
        if state.wave > 3 then
            cat.new(-275 + (state.dw / 2), (state.dh / 2), 400) end
    end
    if temp == 2 then
        if state.wave > 4 then
            pyramid.new(-275 + (state.dw / 2), -275 + (state.dh / 2)) end
        if state.wave > 5 then
            pyramid.new(275 + (state.dw / 2), -275 + (state.dh / 2)) end
        if state.wave > 6 then
            pyramid.new(275 + (state.dw / 2), 275 + (state.dh / 2)) end
        if state.wave > 7 then
            pyramid.new(-275 + (state.dw / 2), 275 + (state.dh / 2)) end
    elseif temp == 1 then
        if state.wave > 4 then
            pyramid.new((state.dw / 2), -275 + (state.dh / 2)) end
        if state.wave > 5 then
            pyramid.new(275 + (state.dw / 2), (state.dh / 2)) end
        if state.wave > 6 then
            pyramid.new((state.dw / 2), 275 + (state.dh / 2)) end
        if state.wave > 7 then
            pyramid.new(-275 + (state.dw / 2), (state.dh / 2)) end
    end
    state.wave = state.wave + 1
end

function gameflow.updateRoomClearTimer(dt)
    if #state.pyramids + #state.cats < 1 then
        if state.shopUsed then return end
        if state.shopTimer > 0 then
            state.shopTimer = state.shopTimer - dt
        else
            gameflow.openShop()
            state.playing = false
        end
    else
        state.shopTimer = 1.5
        state.shopUsed = false
    end
end

function gameflow.drawDeathMenu()
    lg.drawLayer(state.deathMenu.img, state.deathFrame, state.deathMenu.x, state.deathMenu.y + 640, nil, 4, 4, 64, 512)
end

function gameflow.drawShop()
    if state.isShopOpen then
        lg.drawLayer(state.shop.img, state.shopFrame, state.shop.x, state.shop.y, nil, 2, 2, 200, 0)
        lg.draw(state.shop.current[1].img, state.shop.x + 65, state.shop.y + 650, nil, 2, 2, 200)
        lg.draw(state.shop.current[2].img, state.shop.x + 300, state.shop.y + 650, nil, 2, 2, 200)
        lg.draw(state.shop.current[3].img, state.shop.x + 525, state.shop.y + 650, nil, 2, 2, 200)
        lg.drawLayer(state.shopArrow.img, state.shopArrow.frame, (state.dw / 2) + 575, (state.dh / 2) + 125)
    end
end

local cardXOffsets = {65, 300, 525}

function gameflow.handleShopClick(mx, my)
    if not state.isShopOpen then return end
    for i, card in ipairs(state.shop.current) do
        local left  = state.shop.x + cardXOffsets[i] - 400
        local top   = state.shop.y + 650
        local right  = left + 200
        local bottom = top  + 300
        if mx >= left and mx <= right and my >= top and my <= bottom then
            local totalOffset = state.cylPoz + state.shopCylOffset.poz
            local realPoz = ((totalOffset - 1) % 6) + 1
            
            state.fullCyl[realPoz] = card.name
            state.cyl[realPoz] = card.name
            state.shopCylOffset.rot = state.shopCylOffset.rot % 360
            state.shopCylOffset.poz = 1
            state.shopCylOffset.targ = 0
            flux.to(state.shopCylOffset, 0.5, {rot = 0}):ease("linear")
            flux.remove(state.shopCylOffset)
            state.shotsLeft = state.shotsLeft + 1
            state.isShopOpen = false
            state.playing = true
            gameflow.newWave()
            return
        end
    end
end

function gameflow.handleShopKey(key)
    if key == "right" then
        flux.to(state.shopCylOffset, 0.5, {rot = state.shopCylOffset.targ - 60})
        state.shopCylOffset.targ = state.shopCylOffset.targ - 60
        state.shopCylOffset.poz = state.shopCylOffset.poz - 1
    elseif key == "left" then
        flux.to(state.shopCylOffset, 0.5, {rot = state.shopCylOffset.targ + 60})
        state.shopCylOffset.targ = state.shopCylOffset.targ + 60
        state.shopCylOffset.poz = state.shopCylOffset.poz + 1
    end
end

return gameflow