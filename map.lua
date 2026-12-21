-- CLIENT. Puts Cayo Perico on the minimap and the big map.
--
-- The picture and the loader file come from the map art resource named in Config.Map (the
-- BigDaddy postal map). This script only asks the game to draw them. The island is far off to
-- the south east, outside the game's own map pieces, so it is added as one extra piece, and the
-- big map in the pause menu is let to scroll out to it.
--
-- This runs once when the player's game starts and then stops. Nothing here loops. Each step
-- writes one line to the game log, so a map that does not show can be traced.

local map = Config.Map
if not map or not map.on then return end

-- How long to wait for the game to load a file before giving up, in milliseconds.
local GIVE_UP_AFTER <const> = 10000

local function say(text)
    print(('[dps-cayo] map: %s'):format(text))
end

---Waits until `ready` says yes, or gives up.
---@param ready fun(): boolean
---@return boolean loaded
local function waitFor(ready)
    local started = GetGameTimer()

    while not ready() do
        if GetGameTimer() - started > GIVE_UP_AFTER then return false end
        Wait(50)
    end

    return true
end

---Lets the big map scroll out to the island. The pause menu only scrolls as far as the
---furthest blip, so four blips that cannot be seen mark a box around the island.
local function letTheBigMapReach()
    for _, corner in ipairs({ { -1, 1 }, { -1, -1 }, { 1, -1 }, { 1, 1 } }) do
        local blip = AddBlipForCoord(map.middle.x + corner[1] * map.pieceWidth, map.middle.y + corner[2] * map.pieceWidth, 1.0)
        SetBlipDisplay(blip, 4)
        SetBlipAlpha(blip, 0)
    end
end

CreateThread(function()
    -- The art resource may start after this one.
    if not waitFor(function() return GetResourceState(map.art) == 'started' end) then
        return say(('%s is not running, so there is no picture of the island to draw'):format(map.art))
    end

    -- The loader is a small file the game needs before it will take an extra piece.
    local overlay = AddMinimapOverlay(map.loader)
    if not waitFor(function() return HasMinimapOverlayLoaded(overlay) end) then
        return say(('the loader %s did not load (overlay %s)'):format(map.loader, tostring(overlay)))
    end
    SetMinimapOverlayDisplay(overlay, 0.0, 0.0, 100.0, 100.0, 100.0)
    say(('loader ready (overlay %s)'):format(tostring(overlay)))

    RequestStreamedTextureDict(map.dict, false)
    if not waitFor(function() return HasStreamedTextureDictLoaded(map.dict) end) then
        return say(('the picture file %s did not load'):format(map.dict))
    end

    -- The picture is stretched to one map piece, whatever size it was drawn at.
    local size = GetTextureResolution(map.dict, map.name)
    if not size or size.x <= 0 or size.y <= 0 then
        return say(('the picture %s is not in %s'):format(map.name, map.dict))
    end

    CallMinimapScaleformFunction(overlay, 'ADD_SCALED_OVERLAY')
    ScaleformMovieMethodAddParamTextureNameString(map.dict)
    ScaleformMovieMethodAddParamTextureNameString(map.name)
    ScaleformMovieMethodAddParamFloat(map.middle.x)
    ScaleformMovieMethodAddParamFloat(map.middle.y)
    ScaleformMovieMethodAddParamFloat(0.0)                              -- not turned
    ScaleformMovieMethodAddParamFloat(map.pieceWidth / size.x * 100)
    ScaleformMovieMethodAddParamFloat(map.pieceWidth / size.y * 100)
    ScaleformMovieMethodAddParamInt(100)                                -- fully solid
    ScaleformMovieMethodAddParamBool(true)                              -- placed by its middle
    EndScaleformMovieMethod()

    SetStreamedTextureDictAsNoLongerNeeded(map.dict)

    letTheBigMapReach()
    say(('island drawn from %s/%s, picture %dx%d'):format(map.dict, map.name, math.floor(size.x), math.floor(size.y)))
end)
