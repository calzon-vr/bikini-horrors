local endedSong = false
local blackScreenCreated = false

function onEndSong()
	if not endedSong then
		endedSong = true
		
		if not blackScreenCreated then
			makeLuaSprite('blackScreen', '', 0, 0)
			makeGraphic('blackScreen', screenWidth, screenHeight, '000000')
			setObjectCamera('blackScreen', 'hud')
			setProperty('blackScreen.alpha', 1) 
			addLuaSprite('blackScreen', true)
			blackScreenCreated = true
		end

		startVideo('caixabank')
		return Function_Stop
	end


    
	return Function_Continue
end