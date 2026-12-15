precacheImage('stages/TPM/lava')
local ACID_COUNT = 5
local ACID_X = {190.9, 668.9, 1147.5, -286, -764.9}
local ACID_START_Y = 880
local MOVE_X = 478.9 
local MOVE_TIME = 3   
local LOGO_STEP = 2480
local EVENTS = {
    [1167] = {y = 520,   time = 2,   ease = 'quintOut', from = -150},
    [1312] = {y = 420,   time = 0.4, ease = 'quintOut'},
    [1328] = {y = 500,   time = 0.4, ease = 'quintOut'},
    [1344] = {y = 400,   time = 0.4, ease = 'quintOut'},
    [1360] = {y = 470,   time = 0.4, ease = 'quintOut'},
    [1376] = {y = 500,   time = 0.4, ease = 'quintOut'},
    [1392] = {y = 560,   time = 0.4, ease = 'quintOut'},
    [1408] = {y = 540,   time = 0.4, ease = 'quintOut'},
    [1412] = {y = 520,   time = 0.4, ease = 'quintOut'},
    [1416] = {y = 500,   time = 0.4, ease = 'quintOut'},
    [1420] = {y = -1400, time = 0.5, ease = 'backIn'},
    [1676] = {y = 880,   time = 5,   ease = 'quintOut'},
}

local lastStep = nil

local function moveAcid(i)
    doTweenX('acidX' .. i, 'acid' .. i, ACID_X[i] + MOVE_X, MOVE_TIME, 'linear')
end

function onCreatePost()
    for i = 1, ACID_COUNT do
        local tag = 'acid' .. i
        makeAnimatedLuaSprite(tag, 'stages/TPM/LAVA', ACID_X[i], ACID_START_Y)
        addAnimationByPrefix(tag, 'LAVA', 'LAVA', 24, true)
        setObjectCamera(tag, 'camOther')
        scaleObject(tag, 1.25, 1.25)
        playAnim(tag, 'LAVA', true)
        addLuaSprite(tag, true)
        moveAcid(i)
    end

    makeLuaSprite('logo', 'stages/TPM/logopura', 20, 20)
    setObjectCamera('logo', 'camHUD')
    scaleObject('logo', 0.7, 0.7)
    screenCenter('logo')
    setProperty('logo.alpha', 0)
    addLuaSprite('logo', true)
end

function onTweenCompleted(tag)
    local i = tonumber(string.match(tag, '^acidX(%d+)$'))
    if i then
        setProperty('acid' .. i .. '.x', ACID_X[i])
        moveAcid(i)
    end
end

local function runEvent(ev)
    for i = 1, ACID_COUNT do
        local tag = 'acid' .. i
        if ev.from then
            setProperty(tag .. '.y', ev.from)
        end
        doTweenY('acidY' .. i, tag, ev.y, ev.time, ev.ease)
    end
end

function onStepHit()
    if lastStep == nil then lastStep = curStep - 1 end

    for s = lastStep + 1, curStep do
        local ev = EVENTS[s]
        if ev then runEvent(ev) end
        if s == LOGO_STEP then
            setProperty('logo.alpha', 1)
        end
    end

    lastStep = curStep
end
