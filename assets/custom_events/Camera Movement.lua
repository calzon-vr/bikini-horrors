local baseCamSpeed = 1

local function split(str)
    local t = {}
    for part in string.gmatch(str or '', '([^,]+)') do
        t[#t + 1] = part:match('^%s*(.-)%s*$')
    end
    return t
end

local function targetName(s)
    s = (s or ''):lower()
    if s == '0' or s == 'dad' or s == 'opponent' then return 'dad' end
    if s == '1' or s == 'bf' or s == 'boyfriend' or s == 'player' then return 'boyfriend' end
    if s == '2' or s == 'gf' or s == 'girlfriend' then return 'gf' end
    return nil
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
    setVar('camMoveOffX', 0)
    setVar('camMoveOffY', 0)
end

-- Psych llama esto cada vez que mueve la camara; aqui se aplica el offset
function onMoveCamera(focus)
    local ox = getVar('camMoveOffX') or 0
    local oy = getVar('camMoveOffY') or 0
    if ox ~= 0 or oy ~= 0 then
        setProperty('camFollow.x', getProperty('camFollow.x') + ox)
        setProperty('camFollow.y', getProperty('camFollow.y') + oy)
    end
end

function onEvent(name, value1, value2)
    if name ~= 'Camera Movement' then return end

    local v1 = split(value1)
    local v2 = split(value2)

    local target = targetName(v1[1])
    if target == nil then return end

    local doTween = (v1[2] or ''):lower() == 'true'
    local steps = tonumber(v1[3]) or 0
    local ease = v1[4] or 'CLASSIC'
    local classic = ease:upper() == 'CLASSIC'

    setVar('camMoveOffX', tonumber(v2[2]) or 0)
    setVar('camMoveOffY', tonumber(v2[3]) or 0)

    cancelTween('camMoveX')
    cancelTween('camMoveY')

    local oldX = getProperty('camFollow.x')
    local oldY = getProperty('camFollow.y')

   setProperty('isCameraOnForcedPos', true)

    cameraSetTarget(target)

    if classic then
        setProperty('cameraSpeed', baseCamSpeed)
    else
        setProperty('cameraSpeed', 1 / (2.4 * playbackRate))
        if doTween and steps > 0 then
            local newX = getProperty('camFollow.x')
            local newY = getProperty('camFollow.y')
            setProperty('camFollow.x', oldX)
            setProperty('camFollow.y', oldY)
            local time = (stepCrochet / 1000) * steps
            local e = easeName(ease, v2[1])
            doTweenX('camMoveX', 'camFollow', newX, time, e)
            doTweenY('camMoveY', 'camFollow', newY, time, e)
        else
       setProperty('camGame.scroll.x', getProperty('camFollow.x') - screenWidth / 2)
            setProperty('camGame.scroll.y', getProperty('camFollow.y') - screenHeight / 2)
        end
    end
end
