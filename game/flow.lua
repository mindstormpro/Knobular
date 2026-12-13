local state = require("game/state")
local flux = require("libraries/flux")
local gfx = love.graphics

local flow = {}

flow.titleText = gfx.newText(state.font, "Knobular!!")
flow.secondaryTitleText = gfx.newText(state.font, "Press Space to Play!")
function flow:startSet()
  state.roundRequirement = math.floor(state.roundRequirement * 1.1)
  state.inRound = true
end

function flow:dead()
  -- NEED TO DEFINE!!!!!
end

function flow:openSelector()
  flux.to(state, 1, {})
end

function flow:finishSet()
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