
local barH = 0
local tweening = false

local function split(str)
    local t = {}
    for v in string.gmatch(str or '', '[^,]+') do
        t[#t + 1] = v:match('^%s*(.-)%s*$')
    end
    return t
end

local function applyBars(h)
    if h < 0 then h = 0 end
    barH = h
    scaleObject('cinematicBar1', 1, h)        
    setProperty('cinematicBar1.y', -10)
    scaleObject('cinematicBar2', 1, h)
    setProperty('cinematicBar2.y', screenHeight - h + 10)
end

function onCreate()
    makeLuaSprite('cinematicBarSize', nil, 0, 0)
    makeGraphic('cinematicBarSize', 1, 1, '000000')
    setProperty('cinematicBarSize.visible', false)
    addLuaSprite('cinematicBarSize', false)

    for i = 1, 2 do
        local tag = 'cinematicBar' .. i
        makeLuaSprite(tag, nil, 0, 0)
        makeGraphic(tag, screenWidth, 1, '000000')
        setScrollFactor(tag, 0, 0)
        setObjectCamera(tag, 'camHUD')
        addLuaSprite(tag, false)
    end
    applyBars(0)
end

function onEvent(name, value1, value2)
    if name ~= 'Cinematic Bars' then return end

    local v1 = split(value1)
    local v2 = split(value2)

    local tween = (v1[1] or 'true') == 'true'
    local size  = tonumber(v1[2]) or 0.2
    local steps = tonumber(v1[3]) or 4
    local easeN = v2[1] or 'linear'
    local easeT = v2[2] or 'In'
    local cam   = v2[3] or 'camHUD'
   for i = 1, 2 do
        local tag = 'cinematicBar' .. i
        removeLuaSprite(tag, false)
        if cam == 'camHUD' then
            setObjectCamera(tag, 'camGame')
            addLuaSprite(tag, true)
        else
            setObjectCamera(tag, 'camHUD')
            addLuaSprite(tag, false)
        end
    end

    cancelTween('cinematicBarSizeTw')
    tweening = false

    if not tween then
        applyBars((screenHeight / 2) * size + 0.1)
    else
        local ease = (easeN == 'linear') and 'linear' or (easeN .. easeT)
        local dur = ((crochet / 4) / 1000) * steps
        setProperty('cinematicBarSize.y', barH)
        tweening = true
        doTweenY('cinematicBarSizeTw', 'cinematicBarSize', ((screenHeight + 20) / 2) * size, dur, ease)
    end
end

function onUpdate(elapsed)
    if tweening then
        applyBars(getProperty('cinematicBarSize.y'))
    end
end

function onTweenCompleted(tag)
    if tag == 'cinematicBarSizeTw' then
        tweening = false
        applyBars(getProperty('cinematicBarSize.y'))
    end
end
