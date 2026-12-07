local state = {}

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


return state