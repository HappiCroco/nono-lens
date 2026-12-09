-- =========================================================
-- NONO LENS: more on the soldier tooltip (the game's nonoSquare card)
-- 1. CVR: the cover value the soldier stands in. With happiFixes' cover fix
--    on, the best of the covers he stands in (what the save roll uses); off,
--    the first one the game finds, like vanilla.
-- 2. FIX: only when he stands in overlapping cover and the first and the
--    best differ: with the fix on "was N%" (what vanilla would have rolled),
--    with it off (or happiFixes not loaded) "off, best N%". This is how to see
--    the cover fix at work.
-- 3. NET (Classic): "hidden" when a cam net keeps him out of the 6-man squad
--    count, "spotted" while a 222's reveal makes the net not count.
-- Side cover only counts against shots from the far side, and snipers ignore
-- cover: the number is the cover's full value, not one shot's odds.
-- Split out of happiTweaks' script_coverExpanded.lua on 2026-12-08. Needs no
-- other mod; reads its options itself.
-- =========================================================
nonoLens = nonoLens or {}
local NL = nonoLens
local MOD = "nono-lens" -- the mod id (registry ids are lowercase); the Lua global stays nonoLens

-- Used when QuarterMaster has no saved value yet. Keep in step with config.toml.
-- coverFixCompare is off: the FIX line is a check for the curious, not for every player (owner, 2026-12-08).
local DEFAULTS = { coverIndicator = true, coverFixCompare = false, camNetIndicator = true }

function NL.on(id)
    local qm = rawget(_G, "QM")
    local qs = type(qm) == "table" and type(rawget(qm, "settings")) == "table" and qm.settings[MOD]
    local v = DEFAULTS[id]
    if type(qs) == "table" and qs[id] ~= nil then v = qs[id] end -- a saved false must win over a true default
    return v == true or v == 1
end

local function inCircle(dude, g)
    return g.radius ~= 0 and distanceCheck2(dude, g) < g.radius
end

local function inSquare(dude, g)
    return g.width ~= 0 and dude.x > g.x and dude.x < g.x + g.width
        and dude.y > g.y and dude.y < g.y + g.length
end

local function coverFixOn()
    return happiFixes ~= nil and happiFixes.on("coverFix")
end

-- A zone fortified by classicSpecialists keeps its own number (the game
-- identifies zones by it) and carries the value its rolls use in csFortCover.
local function shownCover(g)
    return math.max(g.cover, g.csFortCover or 0)
end

-- First cover found (vanilla's pick) and the best one, or nil, nil.
function NL.covers(soldier)
    local first, best
    for u = 1, #player.groundType do
        local g = player.groundType[u]
        if g.cover > 0 and (inCircle(soldier, g) or inSquare(soldier, g)) then
            local c = shownCover(g)
            if not first then first = c end
            if not best or c > best then best = c end
        end
    end
    return first, best
end

-- The cover the game rolls against (kept as a global: it was happiTweaks').
function getCoverPercentage(soldier)
    if not soldier then return 0 end
    local first, best = NL.covers(soldier)
    if coverFixOn() then return best or 0 end
    return first or 0
end

local function coverColor(p)
    if p >= 75 then return 0, 1, 0 end
    if p >= 50 then return 1, 1, 0 end
    if p >= 25 then return 1, 0.65, 0 end
    return 1, 0, 0
end

-- Classic's squad limit: above 6, vanilla starts sending sizeControl() waves.
-- squadSizer() leaves out soldiers under a cam net, except while player.noCam
-- > 0 (an Sd.Kfz 222 spotted someone under a net: everyone counts for ~5 s).
local function camNetState(soldier)
    if player.gameType ~= 1 or player.mnb2SubGame == 8 then return nil end
    if soldier.faction ~= "allied" or soldier.playerControlled ~= 1 then return nil end
    if not underCamNet(soldier) then return nil end
    if player.noCam > 0 then return "spotted" end
    return "hidden"
end

-- Our lines sit in a small panel against the right edge of vanilla's tooltip
-- box, written like vanilla's CBT/MRL/EXP/HP stats: grey label, coloured
-- value, 1 px black outline, same background colour as the box.
local LABEL = { 192 / 255, 192 / 255, 192 / 255 }
local BLACK = { 0, 0, 0 }
local ROW_H = 20

local function drawStat(label, value, vr, vg, vb, x, y)
    local outline = { BLACK, label, BLACK, value }
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(outline, x - 1, y)
    love.graphics.print(outline, x + 1, y)
    love.graphics.print(outline, x, y - 1)
    love.graphics.print(outline, x, y + 1)
    love.graphics.print({ LABEL, label, { vr, vg, vb }, value }, x, y)
end

local function rowsFor(soldier)
    local rows = {}
    if NL.on("coverIndicator") then
        local p = getCoverPercentage(soldier)
        local r, g, b = coverColor(p)
        rows[#rows + 1] = { "CVR: ", p .. "%", r, g, b }
        if NL.on("coverFixCompare") then
            local first, best = NL.covers(soldier)
            if first and best ~= first then
                if coverFixOn() then
                    rows[#rows + 1] = { "FIX: ", "was " .. first .. "%", 0.4, 0.85, 1 }
                else
                    rows[#rows + 1] = { "FIX: ", "off, best " .. best .. "%", 0.75, 0.75, 0.75 }
                end
            end
        end
    end
    if NL.on("camNetIndicator") then
        local state = camNetState(soldier)
        if state == "hidden" then
            rows[#rows + 1] = { "NET: ", "hidden", 0, 1, 0 }
        elseif state == "spotted" then
            rows[#rows + 1] = { "NET: ", "spotted", 1, 0.2, 0.2 }
        end
    end
    return rows
end

local vanillaNonoSquare = nonoSquare
function nonoSquare(idz, ...)
    vanillaNonoSquare(idz, ...)
    local id = convertedId(idz)
    if id == -1 then return end
    local soldier = player.deployedTroops[id]
    if not soldier then return end
    local rows = rowsFor(soldier)
    if #rows == 0 then return end

    -- same tooltip placement as vanilla nonoSquare
    local mousex = love.mouse.getX() + 20
    local mousey = love.mouse.getY()
    if mousey > 590 then mousey = mousey - 100 end
    if mousex > 1070 then mousex = mousex - 200 end

    local x = mousex + player.screenx + 125   -- right edge of vanilla's 125 px box
    local y = mousey + player.screeny
    -- campaign draws perks in this spot: go below them
    if player.gameType == 0 and soldier.perks and #soldier.perks > 0 then
        y = y + 15 * #soldier.perks + 20
    end

    local font = nonoFont
    love.graphics.setFont(font)
    local w = 0
    for _, row in ipairs(rows) do
        w = math.max(w, font:getWidth(row[1] .. row[2]))
    end

    local r, g, b, a = love.graphics.getColor()
    love.graphics.setColor(love.math.colorFromBytes(56, 56, 56, 56))
    love.graphics.rectangle("fill", x, y, w + 10, #rows * ROW_H + 6)
    for i, row in ipairs(rows) do
        drawStat(row[1], row[2], row[3], row[4], row[5], x + 5, y + 5 + (i - 1) * ROW_H)
    end
    love.graphics.setColor(r, g, b, a)
end

return nonoLens
