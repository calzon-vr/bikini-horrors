-- Camera Position (adaptado del evento de CodeName Engine)
-- value1: x, y, tween, steps                ej: 1950,600,true,4
-- value2: ease, tipo, esOffset              ej: CLASSIC,In,false
--   x, y:     posicion del centro de la camara en el stage
--   tween:    false = instantaneo
--   ease:     CLASSIC (lerp normal de la camara, ignora steps y tipo), linear, quad, cube,
--             quart, quint, sine, expo, circ, back, bounce, elastic, smoothStep, smootherStep
--   tipo:     In / Out / InOut
--   esOffset: true = x,y se suman a la posicion actual de la camara

local baseCamSpeed = 1

local function split(str)
    local t = {}
    for part in string.gmatch(str or '', '([^,]+)') do
        t[#t + 1] = part:match('^%s*(.-)%s*$')
    end
    return t
end

local function easeName(ease, tipo)
    local e = (ease or ''):lower()
    if e == 'linear' then return 'linear' end
    if e == 'smoothstep' then e = 'smoothStep' end
    if e == 'smootherstep' then e = 'smootherStep' end
    local d = (tipo or 'In'):lower()
    if d == 'out' then d = 'Out' elseif d == 'inout' then d = 'InOut' else d = 'In' end
    return e .. d
end

function onCreatePost()
    baseCamSpeed = getProperty('cameraSpeed')
end

function onEvent(name, value1, value2)
    if name ~= 'Camera Position' then return end

    local v1 = split(value1)
    local v2 = split(value2)

    local x = tonumber(v1[1]) or 0
    local y = tonumber(v1[2]) or 0
    local doTween = (v1[3] or ''):lower() == 'true'
    local steps = tonumber(v1[4]) or 0

    local ease = v2[1] or 'CLASSIC'
    local classic = ease:upper() == 'CLASSIC'
    local isOffset = (v2[3] or ''):lower() == 'true'

    local oldX = getProperty('camFollow.x')
    local oldY = getProperty('camFollow.y')

    if isOffset then
        x = oldX + x
        y = oldY + y
    end

    -- el offset de Camera Movement ya no aplica
    setVar('camMoveOffX', 0)
    setVar('camMoveOffY', 0)

    cancelTween('camMoveX')
    cancelTween('camMoveY')

    -- evita que el cambio de seccion mueva la camara y pise el evento
    setProperty('isCameraOnForcedPos', true)

    if classic then
        -- lerp normal de la camara
        setProperty('cameraSpeed', baseCamSpeed)
        setProperty('camFollow.x', x)
        setProperty('camFollow.y', y)
    else
        -- la camara sigue a camFollow sin retraso para que el tween dure lo indicado
        setProperty('cameraSpeed', 1 / (2.4 * playbackRate))
        if doTween and steps > 0 then
            local time = (stepCrochet / 1000) * steps
            local e = easeName(ease, v2[2])
            doTweenX('camMoveX', 'camFollow', x, time, e)
            doTweenY('camMoveY', 'camFollow', y, time, e)
        else
            -- instantaneo
            setProperty('camFollow.x', x)
            setProperty('camFollow.y', y)
            setProperty('camGame.scroll.x', x - screenWidth / 2)
            setProperty('camGame.scroll.y', y - screenHeight / 2)
        end
    end
end
