local bopInterval = 2
function onCreatePost()

    makeLuaSprite('marca', 'credits/sol', 0, 585)
    scaleObject('marca', 0.75 , 0.75)
    setObjectCamera('marca', 'camOther')
    addLuaSprite('marca', true)
    screenCenter('marca', 'x')
    setProperty("marca.x", 1260 - getProperty("marca.width"));
    setProperty("marca.y", 701.25 - getProperty("marca.height"));    	
	setProperty('marca.alpha', 1)

	if songName == 'freeplay' then
	setProperty("marca.alpha", 0)
	end
	
	    if downscroll then
  
    setProperty('marca.y', 10)
    end
end

function onBeatHit()
	if curBeat % bopInterval == 0 then
	
	scaleObject('marca', 0.78, 0.78)
	doTweenX('iconauohsdohjas3', 'marca.scale', 0.75, crochet/1000, 'circOut')
	doTweenY('iconauohsdohjas4', 'marca.scale', 0.75, crochet/1000, 'circOut')
end
end

