-- HaxHeadroom — Powerglove Arcade Hub showcase.
-- 23Studios visual_pack_factory candidates loaded here as ground truth.
-- Single-room vertical slice. Walk Newb around. Show off the art.

import "CoreLibs/graphics"
import "CoreLibs/sprites"
import "CoreLibs/timer"
import "CoreLibs/crank"

local gfx <const> = playdate.graphics

-- ===== Assets ==========================================================
-- 400x240 room background (Powerglove Arcade Hub v011 from the factory).
local roomImg = gfx.image.new("images/room_powerglove_hub")
assert(roomImg, "room_powerglove_hub.png missing")

-- 64x64 Newb sprites. v002 + v003 from newb_v2_character_pack.
local newbIdle = gfx.image.new("images/newb_idle")
local newbWalk = gfx.image.new("images/newb_walk")
assert(newbIdle and newbWalk, "newb sprites missing")

-- ===== Save / state ====================================================
-- Live-read pattern (mirror HAKCD chrome_theme): always pull current
-- state, no scene-init caching. Future: hook to asset_library picks.
local STATE = {
    newb_x = 200,
    newb_y = 200,
    newb_frame = 0,   -- 0 = idle, 1 = walking
    crank_phase = 0,  -- accumulates crank for the powerglove glow cycle
}

-- ===== Newb sprite =====================================================
local newbSprite = gfx.sprite.new(newbIdle)
newbSprite:moveTo(STATE.newb_x, STATE.newb_y)
newbSprite:setZIndex(10)
newbSprite:add()

-- ===== Room background as sprite =======================================
local roomSprite = gfx.sprite.new(roomImg)
roomSprite:moveTo(200, 120)
roomSprite:setZIndex(0)
roomSprite:setIgnoresDrawOffset(false)
roomSprite:add()

-- ===== Interaction stations (invisible hotboxes) =======================
-- Match the v3 room kit spec station positions. Player walks into one,
-- gets a label. Future: hook each into its own minigame.
local stations = {
    { name = "Powerglove Testing Bench", x = 200, y = 120, w = 80,  h = 80 },
    { name = "Powerglove Calibration",   x = 280, y = 120, w = 50,  h = 50 },
    { name = "Powerglove Charging Dock", x = 60,  y = 120, w = 40,  h = 40 },
    { name = "RF Scanner",               x = 340, y = 130, w = 50,  h = 50 },
    { name = "CRT Workstation",          x = 320, y = 180, w = 60,  h = 50 },
    { name = "Hacker Workbench",         x = 60,  y = 180, w = 60,  h = 40 },
}

local activeStation = nil

local function stationAtNewb()
    for _, s in ipairs(stations) do
        if math.abs(STATE.newb_x - s.x) < s.w / 2
           and math.abs(STATE.newb_y - s.y) < s.h / 2 then
            return s
        end
    end
    return nil
end

-- ===== Input / update ==================================================
local WALK_SPEED <const> = 2
local FRAME_FLIP_EVERY <const> = 8

local frameTick = 0

function playdate.update()
    -- Movement (dpad).
    local moved = false
    if playdate.buttonIsPressed(playdate.kButtonLeft) then
        STATE.newb_x = STATE.newb_x - WALK_SPEED; moved = true
    elseif playdate.buttonIsPressed(playdate.kButtonRight) then
        STATE.newb_x = STATE.newb_x + WALK_SPEED; moved = true
    end
    if playdate.buttonIsPressed(playdate.kButtonUp) then
        STATE.newb_y = STATE.newb_y - WALK_SPEED; moved = true
    elseif playdate.buttonIsPressed(playdate.kButtonDown) then
        STATE.newb_y = STATE.newb_y + WALK_SPEED; moved = true
    end
    -- Clamp to screen.
    STATE.newb_x = math.max(20, math.min(380, STATE.newb_x))
    STATE.newb_y = math.max(40, math.min(220, STATE.newb_y))

    -- Walk-cycle frame flip.
    if moved then
        frameTick = frameTick + 1
        if frameTick >= FRAME_FLIP_EVERY then
            frameTick = 0
            STATE.newb_frame = 1 - STATE.newb_frame
        end
    else
        STATE.newb_frame = 0
        frameTick = 0
    end

    -- Crank drives the Powerglove glow phase (placeholder for future
    -- chrome-theme live-read pattern).
    local change = playdate.getCrankChange()
    STATE.crank_phase = (STATE.crank_phase + change) % 360

    -- Apply visuals.
    newbSprite:setImage(STATE.newb_frame == 0 and newbIdle or newbWalk)
    newbSprite:moveTo(STATE.newb_x, STATE.newb_y)

    activeStation = stationAtNewb()

    gfx.sprite.update()
    playdate.timer.updateTimers()

    -- HUD: station label + crank phase, drawn over the sprites each frame.
    if activeStation then
        gfx.setColor(gfx.kColorBlack)
        gfx.fillRect(0, 0, 400, 20)
        gfx.setColor(gfx.kColorWhite)
        gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
        gfx.drawText("[A] " .. activeStation.name, 6, 4)
        gfx.setImageDrawMode(gfx.kDrawModeCopy)
    end
    -- Crank dial in top-right.
    gfx.setColor(gfx.kColorBlack)
    gfx.fillRect(340, 0, 60, 20)
    gfx.setColor(gfx.kColorWhite)
    gfx.setImageDrawMode(gfx.kDrawModeFillWhite)
    gfx.drawText(string.format("CRANK %3d", math.floor(STATE.crank_phase)),
                 346, 4)
    gfx.setImageDrawMode(gfx.kDrawModeCopy)
end

function playdate.AButtonDown()
    if activeStation then
        -- Future: hand off to a per-station minigame scene.
        print("interact:", activeStation.name)
    end
end
