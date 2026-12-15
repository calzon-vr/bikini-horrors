function onEvent(name, value1, value2)
if name == "Camera Zoom" then
params = stringSplit(value1, ",")
params2 = stringSplit(value2, ",")
enableTween = params[1] == "true"
zoomAmount = tonumber(params[2])
camera = params[3]
durationBeats = tonumber(params[4])
easeType = params2[1]
easeDirection = params2[2]
useDirect = params2[3] == "direct"
multiplyCurrentZoom = params2[4] == "true"
finalZoom = zoomAmount
if multiplyCurrentZoom then
finalZoom = finalZoom * getProperty(camera .. ".zoom")
end
duration = (stepCrochet / 1000) * durationBeats
if not enableTween then
setProperty(camera .. ".zoom", finalZoom)
setProperty("defaultCamZoom", finalZoom)
else
cancelTween('b')
doTweenZoom("b",camera,finalZoom,duration,easeType .. easeDirection)
end
end
end

function onTweenCompleted(t)
if t=='b' then
setProperty('defaultCamZoom',getProperty('camGame.zoom'))
end
end