local state = {}

local gfx = love.graphics

function math.clamp(low, n, high) return math.min(math.max(n, low), high) end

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

-- tween group
state.gameTweens = nil

-- dial
state.dialAngle = 0
state.dialx = 0
state.dialy = 0
state.dialDirection = 1
state.rotating = false
state.rotationSpeed = 0
state.dialSlots = {{used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = nil}, {used = false, type = "star"}}

-- slot data
state.starImg = gfx.newImage("assets/dial/11.png")


-- font
state.font = gfx.newFont("assets/font.ttf", 64)

return state