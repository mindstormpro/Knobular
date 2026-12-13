local state = require("game/state")
local flux = require("libraries/flux")
local cupid = require("libraries/cupid")
local gfx = love.graphics

local flow = {}

flow.titleText = gfx.newText(state.font, "Knobular!!")
flow.secondaryTitleText = gfx.newText(state.font, "Press Space to Play!")

function flow:startSet()
  state.roundRequirement = math.floor(state.roundRequirement * 1.1)
  state.scoreReqText = gfx.newText(state.font, "Score Req: " .. tostring(state.roundRequirement))
  state.inRound = true
  state.score = 0
  state.dialDirection = 0
end

function flow:dead()
  gfx.setColor(1, 1, 1)
  gfx.draw(state.deathText, state.dw / 2, state.dh / 2, 0, 2, 2, state.deathText:getWidth() / 2, state.deathText:getHeight() / 2)
end

function flow:handleMouse()
  if state.playing and not state.inRound and state.lastMouse and state.selectedItem ~= 0 then
    self:closeSelector()
  end
end

function flow:openSelector()
  state.selectorX, state.selectorY = state.dw / 2 - 700, -1000
  flux.to(state, 1, {dialx = state.dw / 2 + 450, dialAngle = 0,}):ease("cubicout"):oncomplete(self.openSelector2ndStage)
  state.selectorItems[1] = state.validSlots[math.random(1, #state.validSlots - 1)]
  state.selectorItems[2] = state.validSlots[math.random(1, #state.validSlots - 1)]
  state.selectorItems[3] = state.validSlots[math.random(1, #state.validSlots - 1)]
end

function flow:closeSelector()
  state.closingSelector = true
  state.selectorItemx, state.selectorItemy = state.selectorX, state.selectorY + ((state.selectedItem - 2) * 200)
  flux.to(state, 1, {dialx = state.dw / 2, selectorY = -1000}):ease("cubicout")
end

function flow:handleKey(key)
  if key == "right" then
    state.selectedSlot = state.selectedSlot - 1
    if state.selectedSlot == 0 then
      state.selectedSlot = 10
      flux.to(state, 0.4, {dialAngle = state.dialAngle + ((360/11) * 2)}):ease("cubicout")
    else
      flux.to(state, 0.2, {dialAngle = state.dialAngle + (360/11)}):ease("cubicout")
    end
  elseif key == "left" then
    state.selectedSlot = state.selectedSlot + 1
    if state.selectedSlot == 11 then
      state.selectedSlot = 1
      flux.to(state, 0.4, {dialAngle = state.dialAngle - ((360/11) * 2)}):ease("cubicout")
    else
      flux.to(state, 0.2, {dialAngle = state.dialAngle - (360/11)}):ease("cubicout")
    end
  elseif key == "space" then
    state.dialSlots[state.selectedSlot].type = state.selectorItems[state.selectedItem]
    state.closingSelector = false
    self:startSet()
  end
end

function flow:selectorUpdate(dt)
  if state.closingSelector then return end
  local mx, my = love.mouse.getPosition()
  local radius = 80
  if math.abs(state.selectorX - mx) <= radius then
    if math.abs((state.selectorY - 200) - my) <= radius then
      state.selectedItem = 1
    elseif math.abs((state.selectorY) - my) <= radius then
      state.selectedItem = 2
    elseif math.abs((state.selectorY + 200) - my) <= radius then
      state.selectedItem = 3
    else
      state.selectedItem = 0
    end
  else
    state.selectedItem = 0
  end
end

local function selectorTweenUpdater()
  local current = math.floor( -1 * (state.dialAngle) / (360/11)) + 1
  if current > 0 and current < #state.dialSlots + 1 then
    if state.dialSlots[current].used then
      state.dialSlots[current].used = false
    end
  end
end

function flow.openSelector2ndStage()
  flux.to(state, 2, {selectorY = state.dh / 2}):ease("cubicout")
  flux.to(state, 2, {dialAngle = -360}):ease("cubicin"):onupdate(selectorTweenUpdater)
end
function flow:drawSelector()
  gfx.setColor(1, 1, 1)
  gfx.draw(state.selectorImg, state.selectorX, state.selectorY, 0, 0.7, 0.7, state.selectorImg:getWidth() / 2, state.selectorImg:getHeight() / 2)
  if state.selectorItems then
    if state.closingSelector then 
      gfx.draw(state.slotImages[state.selectorItems[state.selectedItem]], state.selectorItemx , state.selectorItemy, 0, 0.14, 0.14, state.slotImages[state.selectorItems[state.selectedItem]]:getWidth() / 2, state.slotImages[state.selectorItems[state.selectedItem]]:getHeight() / 2) 
      for i = 1, 3 do
        if i ~= state.selectedItem then
          gfx.draw(state.slotImages[state.selectorItems[i]], state.selectorX , state.selectorY - 200, 0, 0.14, 0.14, state.slotImages[state.selectorItems[i]]:getWidth() / 2, state.slotImages[state.selectorItems[i]]:getHeight() / 2)
        end
      end
    else
      gfx.draw(state.slotImages[state.selectorItems[1]], state.selectorX , state.selectorY - 200, 0, 0.14, 0.14, state.slotImages[state.selectorItems[1]]:getWidth() / 2, state.slotImages[state.selectorItems[1]]:getHeight() / 2)
      gfx.draw(state.slotImages[state.selectorItems[2]], state.selectorX , state.selectorY, 0, 0.14, 0.14, state.slotImages[state.selectorItems[2]]:getWidth() / 2, state.slotImages[state.selectorItems[2]]:getHeight() / 2)
      gfx.draw(state.slotImages[state.selectorItems[3]], state.selectorX , state.selectorY + 200, 0, 0.14, 0.14, state.slotImages[state.selectorItems[3]]:getWidth() / 2, state.slotImages[state.selectorItems[3]]:getHeight() / 2)
    end
      if state.selectedItem ~= 0 then
      gfx.draw(state.slotDescriptions[state.selectorItems[state.selectedItem]], state.selectorX + 200, state.selectorY + (200 * (state.selectedItem - 2)), 0, 1, 1, 0, state.slotDescriptions[state.selectorItems[state.selectedItem]]:getHeight() / 2)
    end
  end

end

function flow:finishSet()
  state.rotationSpeed = 0
  state.rotating = false
  state.dialDirection = 0
  state.inRound = false
  if state.score < state.roundRequirement then
    state.dead = true
    state.playing = false
    self:dead()
    return
  end
  self:openSelector()
end

function flow:drawStartMenu()
  gfx.setColor(love.math.colorFromBytes(245, 110, 157))
  gfx.draw(self.titleText, state.dw / 2, state.dh /2 - 300, 0, 3, 3, self.titleText:getWidth() / 2, self.titleText:getHeight() / 2)
  gfx.draw(self.secondaryTitleText, state.dw / 2, state.dh /2 +  300, 0, 3, 3, self.secondaryTitleText:getWidth() / 2, self.secondaryTitleText:getHeight() / 2)
  
end

return flow