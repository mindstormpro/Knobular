local state = {}

local gfx = love.graphics

function math.clamp(low, n, high) return math.min(math.max(n, low), high) end

-- font
state.font = gfx.newFont("assets/font.ttf", 64)
state.font:setFilter( "nearest", "nearest" )
-- window
state.dw, state.dh = nil, nil
state.scale = 2
state.downsize = 16

-- bump world
state.world = nil

-- rng
state.rng = love.math.newRandomGenerator(love.timer.getTime())

-- game
state.playing = false
state.inRound = false
state.dead = false
state.closingSelector = false
state.lastMouse = false



-- UI
state.deathText = gfx.newText(state.font, "You Ded, Press R to try again :3")

-- selector stuff
state.selectorImg = gfx.newImage("assets/ui/game/selector.png")
state.selectorX, state.selectorY = 0, 0
state.selectorItems = {}
state.selectedItem = 0
state.selectorItemx, state.selectorItemy = 0, 0
state.selectedSlot = 1

state.roundRequirement = 1


state.rescore = 0
state.score = 0
state.scoreText = love.graphics.newText(state.font, "Score: 0")
state.scoreReqText = love.graphics.newText(state.font, "Score Req: 100")
state.scoreTextRot = 0
state.scoreTextColor = love.math.colorFromBytes(255, 255, 255)
state.scoreTextRotSpeed = 0
state.scoreTextRotTime = 0
state.scoreTextColorTweens = {}
-- tween group
state.gameTweens = nil
state.nonGameTweens = nil

-- dial
state.dialAngle = 0
state.dialx = 0
state.dialy = 0
state.dialDirection = 1
state.rotating = false
state.rotationSpeed = 0
state.dialSlots = {{used = false, type = "plus"}, {used = false, type = "arrow"}, {used = false, type = "circle"}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = "star"}}


-- slots
state.validSlots = {"arrow", "plus", "circle", "star"}
state.slotImages = {}
state.slotImages["star"] = gfx.newImage("assets/dial/11.png")
state.slotImages["plus"] = gfx.newImage("assets/dial/plus.png")
state.slotImages["arrow"] = gfx.newImage("assets/dial/arrow.png")
state.slotImages["circle"] = gfx.newImage("assets/dial/circle.png")

state.slotDescriptions = {}
state.slotDescriptions["plus"] = gfx.newText(state.font, "Scores itself twice when \nscored, effectively \ndoubling the gained score.")
state.slotDescriptions["arrow"] = gfx.newText(state.font, "Triggers and scores the \nlowest adjacent slot \nwithout using it.")
state.slotDescriptions["circle"] = gfx.newText(state.font, "When triggered, the next \nslot you manually trigger \ngets triggered twice. ")

--sfx
state.scoreSound = love.audio.newSource("assets/sounds/scoreSound.wav", "static")

return state