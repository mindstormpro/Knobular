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

-- player
state.px, state.py = nil, nil
state.playerSpeed = 300
state.player = nil
state.playerImg = nil

-- health
state.health = 5
state.heartFrame = 1
state.heartAnimTimer = 0.075
state.safeTimer = 0
state.safeDelay = 3

-- game
state.playing = true
state.dead = false

-- tween group
state.gameTweens = nil

-- level art
state.level = nil

-- entity collections
state.cats = {}
state.pyramids = {}
state.bullets = {}

-- Cat Speed value, changes each wave
state.catSpeed = 400

-- assets
state.enemyTypes = {
  {name = "cat", frames = 26},
  {name = "pyramid", frames = 11}
}
state.playerAnims = {
  {name = "revi", frames = 4},
  {name = "cylinder", frames = 2}
}
state.uiAnims = {
  {name = "heart", frames = 2},
  {name = "dead-sign", frames = 2},
  {name = "shop", frames = 2},
  {name = "shopArrow", frames = 2}
}
state.bulletTypes = {"reg", "tp", "pierce", "burst"}

state.enemyImg = {}
state.playerAnimImg = {}
state.uiImg = {}

-- revi / cylinder
state.reviFrameDelay = 0.1
state.reviAnimPoz = 1
state.reviFrameTimer = 0.1
state.reviFlipped = 1
state.reviAnimPause = true
state.reviCanShoot = true
state.reviDir = 0
state.hasFiredThisAnim = false

state.angleVel = 0
state.stiffness = 140
state.damping = 22

state.fullCyl = {"reg", "tp", nil, "reg", nil, nil}
state.cyl = {"reg", "tp", nil, "reg", nil, nil}
state.cylPoz = 1
state.cylFrame = 1
state.cylAnimTimer = 0.075
state.cylTurnTimer = 0
state.cylDir = {a = 0, r = 0}
state.shotsLeft = 6

-- bullets
state.bulletImgArr = {}
state.bulletSpeed = 1800
state.bulletLife = 1.2

state.burstQueue = 0
state.burstTimer = 0

-- muzzle constants
state.muzzleLocalX, state.muzzleLocalY = 24, 6
state.originX, state.originY = 13 - 28, 7

-- death menu
state.deathMenu = {img = nil, x = 0, y = -1000}
state.deathFrame = 1
state.deathFrameTimer = 0.075

-- shop
state.shop = {x = nil, y = -1000, img = nil, current = {}}
state.shopTimer = 0
state.isShopOpen = false
state.shopUsed = false
state.shopFrame = 1
state.shopCards = {}
state.shopArrow = {img = nil, frame = 1}
state.shopCylOffset = {rot = 0, targ = 0, poz = 1}

-- the wave system
state.wave = 1

return state