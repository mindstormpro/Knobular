local state = {}

local gfx = love.graphics

function math.clamp(low, n, high) return math.min(math.max(n, low), high) end

-- font
state.font = gfx.newFont("assets/font.ttf", 64)

-- window
state.dw, state.dh = nil, nil
state.scale = 2
state.downsize = 16

-- bump world
state.world = nil

-- rng
state.rng = love.math.newRandomGenerator(love.timer.getTime())

-- game
state.playing = true
state.dead = false

state.roundRequirement = 100

state.score = 0
state.scoreText = love.graphics.newText(state.font, "Score: 0")
state.scoreTextRot = 0
state.scoreTextColor = love.math.colorFromBytes(255, 255, 255)
state.scoreTextRotSpeed = 0
state.scoreTextRotTime = 0
state.scoreTextColorTweens = {}
-- tween group
state.gameTweens = nil

-- dial
state.dialAngle = 0
state.dialx = 0
state.dialy = 0
state.dialDirection = 1
state.rotating = false
state.rotationSpeed = 0
state.dialSlots = {{used = false, type = "plus"}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = "star"}}

-- slot data
state.starImg = gfx.newImage("assets/dial/11.png")
state.plusImg = gfx.newImage("assets/dial/plus.png")
  


--sfx
state.scoreSound = love.audio.newSource("assets/sounds/scoreSound.wav", "static")

return state