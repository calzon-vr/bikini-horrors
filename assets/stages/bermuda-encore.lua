local direccionTermonuclear = 'stages/LEFA/'
local LOOP_PREFIX = ''
local LOOP_FPS = 24
local SUELO_Y = {
	suelo2 = -484.812065786569,
	suelo3 = -534.076067168963,
	suelo4 = -510.081117802847
}
local SUELO_DESPLAZ = 1700
local CHEERS = {'cheer', 'cheer2', 'cheer3', 'cheer4', 'cheer5', 'cheer6'}

local SCALES = {
	cielo         = 1.5,
	cielo_ciudad  = 1.5,
	guater_house  = 1.4,
	retro_edif1   = 1.5,
	retro_edif2   = 1.5,
	suelo1        = 1.5,
	suelo2        = 1.5,
	suelo3        = 1.5,
	suelo4        = 1.5
}

local function pene(tag, x, y, scroll, front, alpha)
	makeLuaSprite(tag, direccionTermonuclear .. tag, x, y)
	setProperty(tag .. '.antialiasing', false)
	if scroll then setScrollFactor(tag, scroll, scroll) end
	if alpha then setProperty(tag .. '.alpha', alpha) end
	addLuaSprite(tag, front)
end

local function actorPorno(tag, img, x, y, scroll, front, alpha)
	local base = direccionTermonuclear .. img
	if checkFileExists('images/' .. base .. '.xml') then
		makeAnimatedLuaSprite(tag, base, x, y)
		addAnimationByPrefix(tag, 'loop', LOOP_PREFIX, LOOP_FPS, true)
		objectPlayAnimation(tag, 'loop', true)
	else
		makeLuaSprite(tag, base, x, y)
	end
	setProperty(tag .. '.antialiasing', false)
	if scroll then setScrollFactor(tag, scroll, scroll) end
	if alpha then setProperty(tag .. '.alpha', alpha) end
	addLuaSprite(tag, front)
end

function onCreate()
	makeLuaSprite('red', nil, 0, 0)
	makeGraphic('red', 1280, 720, 'FF0000')
	setScrollFactor('red', 0, 0)
	scaleObject('red', 5, 5, false)
	addLuaSprite('red', false)
	local cheerX = {-281, -681, 119, 519, 919, 1319}
	for i, tag in ipairs(CHEERS) do
		actorPorno(tag, 'cheer', cheerX[i], -2016, 0.7, false, 0)
		setProperty(tag .. '.active', false)
	end
	actorPorno('sketch_crowd', 'sketch_crowd', -281, -1996, 0.9, false)
	
	pene('cielo_ciudad', -281, -1946, 0.4, false)
	scaleObject('cielo_ciudad', SCALES.cielo_ciudad, SCALES.cielo_ciudad)

	pene('nubes', -281, -1946, 0.4, false)
	
	pene('retro_edificio2', -281, -1946, 0.6, false)
	scaleObject('retro_edificio2', SCALES.retro_edif2, SCALES.retro_edif2)

	pene('retro_edificio1', -281, -1946, 0.8, false)
	scaleObject('retro_edificio1', SCALES.retro_edif1, SCALES.retro_edif1)

	pene('carretera', -281, -1960, 0.97, false)
	pene('retro_suelo', -281, -1946, 1, false)
	actorPorno('retrocrowd', 'retrocrowd', -281, -1946, 1, false)
	
	pene('cielo', -798.979489803753, -492.974541723441, 0.4, false)
	scaleObject('cielo', SCALES.cielo, SCALES.cielo)

	pene('suelo4', -882.639456476433, SUELO_Y.suelo4 + SUELO_DESPLAZ, 0.7, false)
	scaleObject('suelo4', SCALES.suelo4, SCALES.suelo4)

	pene('suelo3', -793.431354951505, SUELO_Y.suelo3 + SUELO_DESPLAZ, 0.8, false)
	scaleObject('suelo3', SCALES.suelo3, SCALES.suelo3)

	pene('suelo2', -716.608925550968, SUELO_Y.suelo2 + SUELO_DESPLAZ, 0.8, false)
	scaleObject('suelo2', SCALES.suelo2, SCALES.suelo2)

	pene('suelo1', -719.167388792657, -480.791795921238, nil, false)
	scaleObject('suelo1', SCALES.suelo1, SCALES.suelo1)

	pene('guater_house', -1200, -750, nil, false)
	scaleObject('guater_house', SCALES.guater_house, SCALES.guater_house)

	actorPorno('blancura', 'blancura', -320, -220, nil, false, 0)
	scaleObject('blancura', 0.67, 0.67)
	setScrollFactor('blancura', 0, 0)
	setProperty('blancura.antialiasing', true)
	setObjectCamera('blancura', 'camHUD')
end

function onCreatePost()
	setProperty('camZooming', true)
end

function onStepHit()
	if curStep == 512 then
		setProperty('guater_house.alpha', 0)
	end
	if curStep == 521 then
		for i = 0, getProperty('strumLineNotes.length') - 1 do
			setPropertyFromGroup('strumLineNotes', i, 'alpha', 1)
		end
	end
	if curStep == 775 then
		doTweenY('suelo2Up', 'suelo2', SUELO_Y.suelo2, 3, 'quintOut')
		doTweenY('suelo3Up', 'suelo3', SUELO_Y.suelo3, 3.2, 'quintOut')
		doTweenY('suelo4Up', 'suelo4', SUELO_Y.suelo4, 3.4, 'quintOut')
	end
	if curStep == 1440 then
		setProperty('suelo1.alpha', 0)
		setProperty('suelo2.alpha', 0)
		setProperty('suelo3.alpha', 0)
		setProperty('suelo4.alpha', 0)
		setProperty('cielo.alpha', 0)
		setProperty('blancura.alpha', 1)
	end
	if curStep == 1968 then
		setProperty('blancura.alpha', 0)
		setProperty('retro_suelo.alpha', 0)
		setProperty('carretera.alpha', 0)
		setProperty('retro_edificio1.alpha', 0)
		setProperty('retro_edificio2.alpha', 0)
		setProperty('cielo_ciudad.alpha', 0)
		setProperty('retrocrowd.alpha', 0)
		setProperty('retrocrowd.active', false)
		setProperty('nubes.alpha', 0)
	end
	if curStep == 2224 then
		for _, tag in ipairs(CHEERS) do
			setProperty(tag .. '.alpha', 1)
			setProperty(tag .. '.active', true)
		end
	end
end