local screenVignette = 'screenVignette'
local curAlpha = 0

function onCreatePost()
    if not shadersEnabled then
        close(true)
        return
    end

    makeLuaSprite(screenVignette, 'vignette', 0, 0)

    setObjectCamera(screenVignette, 'hud')

    scaleObject(screenVignette,        screenWidth / getProperty(screenVignette .. '.width'),        screenHeight / getProperty(screenVignette .. '.height')    )

    screenCenter(screenVignette)
    setProperty(screenVignette .. '.alpha', curAlpha)
    setProperty(screenVignette .. '.color', getColorFromHex('000000'))

    addLuaSprite(screenVignette, true)
end

function onEvent(name, value1, value2)
    if name ~= 'Screen Vignette' then return end

    -- value1 = instant?,alpha
    -- value2 = beats

    local data = {}
    for v in string.gmatch(value1 .. ',', '(.-),') do
        table.insert(data, v)
    end

    local instant = not (data[1] == 'true')
    local newAlpha = tonumber(data[2]) or 0
    local beats = tonumber(value2) or 1

    local duration = (crochet / 1000 / 4) * beats

    if instant then
        curAlpha = newAlpha
        setProperty(screenVignette .. '.alpha', curAlpha)
    else
        cancelTween('vignetteAlpha')
        doTweenAlpha('vignetteAlpha', screenVignette, newAlpha, duration, 'quadOut')
    end
end

function onTweenCompleted(tag)
    if tag == 'vignetteAlpha' then
        curAlpha = getProperty(screenVignette .. '.alpha')
    end
end

function onDestroy()
    removeLuaSprite(screenVignette, true)
end