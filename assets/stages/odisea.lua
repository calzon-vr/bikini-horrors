local direccionTermonuclear = 'stages/odisea/'

local SILLAS_ABAJO = 2020
local SILLAS_ARRIBA = 510

local PUB1_ABAJO = 2800  
local PUB1_ARRIBA = 580

local PUB2_ABAJO = 2800  
local PUB2_ARRIBA = 580

local luces_y0 = -1569     
local luces_y1 = 131
local luces_y2 = 231
local luces_x2 = 2463
local luces_y3 = 181
local luces_x3 = 1113
local ANGEL_ARRIBA = -3333
local ANGEL_ABAJO  = -1033

local function tungtungsahur(tag, x, y, front, alpha, scale)
	makeLuaSprite(tag, direccionTermonuclear .. tag, x, y)
	if scale then scaleObject(tag, scale, scale) end
	if alpha then setProperty(tag .. '.alpha', alpha) end
	addLuaSprite(tag, front)
end

local function animadoyeso(tag, x, y, front, alpha, scale, anims)
	makeAnimatedLuaSprite(tag, direccionTermonuclear .. tag, x, y)
	for _, a in ipairs(anims) do
		addAnimationByPrefix(tag, a[1], a[1], a[2], a[3])
	end
	if scale then scaleObject(tag, scale, scale) end
	if alpha then setProperty(tag .. '.alpha', alpha) end
	addLuaSprite(tag, front)
end

function onCreate()
	tungtungsahur('teatrofondo1', -1403,-701, false,1,2.5)
	tungtungsahur('teatrofondoacto2', -1403, -701, false, 0,2.5)
	tungtungsahur('teatrofondoacto3', -1403, -701, false, 0,2.5)
	animadoyeso('bolaspelota', -200, -1000, false, 0, 1.9, {{'caer', 24, false},{'MUERTO', 24, true}})
	animadoyeso('bolasangel', -670, ANGEL_ARRIBA, false, 0, 3, {{'TODAENTERA', 24, false},{'TODAENTERA0000', 24, true}})
	tungtungsahur('cortinasuperior1', 271, -801, false,2)
	tungtungsahur('elmejor', -1403, -701, true, 0,2.5)
	tungtungsahur('lucecitas', 163, luces_y0, true, 0.6, 1.3)
	setProperty('lucecitas.blend',0)
	animadoyeso('CORTINAS', -191, -701, true, 0.01, 3.3, {{'cerrar', 20, false},{'abrir', 24, false}})--60%
	objectPlayAnimation('CORTINAS', 'abrir', true)
	tungtungsahur('teatropp1', -1403, -701, true,1,2.5)
	animadoyeso('CHEZZAR', 1247, -1000, true, 1, 2.5, {{'MUERTO', 24, true}})
	playAnim('CHEZZAR', 'MUERTO', true)
	tungtungsahur('taburete', 6348, 1293, true, nil, 4.5)
	tungtungsahur('focos1', -892, -701, true,1,2)
	tungtungsahur('focosacto3', -892, -701, true, 0,2)
	
	tungtungsahur('sillaspublico', -1386, SILLAS_ABAJO, true, 1, 5)

	animadoyeso('PUBLICO1', 900, PUB1_ABAJO, true, 1, 3.2, {{'anim', 24, false}})
	animadoyeso('PUBLICO2', 900, PUB2_ABAJO, true, 0.01, 3.2, {{'anim', 24, false}})
end

function onCreatePost()
    setProperty('gfGroup.alpha',0)
	setProperty('camZooming', true)
	makeLuaSprite('blackOverlay', nil, 0, 0)
	makeGraphic('blackOverlay', screenWidth, screenHeight, '000000')
	setScrollFactor('blackOverlay', 0, 0)
	setObjectCamera('blackOverlay', 'camHUD')
	addLuaSprite('blackOverlay', true)
end

function onSongStart()
	removeLuaSprite('blackOverlay', true)
end

function onStepHit()
	if curStep == 512 then
		doTweenAlpha('elmejorIn', 'elmejor', 1, 0.8, 'linear')
	end
	if curStep == 530 then
		doTweenY('luceY1', 'lucecitas', luces_y1, 1.3, 'quadInOut')
	end
	if curStep == 588 then
		playAnim('bolaspelota', 'caer', true)
		setProperty('bolaspelota.alpha', 1)
		doTweenY('luceY2', 'lucecitas', luces_y2, 1, 'quintInOut')
		doTweenX('luceX2', 'lucecitas', luces_x2, 1, 'quintInOut')
	end
	if curStep == 608 then
		doTweenY('luceY3', 'lucecitas', luces_y3, 1, 'quintInOut')
		doTweenX('luceX3', 'lucecitas', luces_x3, 1, 'quintInOut')
	end
	if curStep == 648 then
		setProperty('lucecitas.alpha', 0)
		setProperty('elmejor.alpha', 0)
	end
	if curStep == 920 then
		setProperty('CORTINAS.alpha', 1)
		playAnim('CORTINAS', 'cerrar', true)
		playAnim('PUBLICO1', 'anim', true)
		doTweenY('publico1Up', 'PUBLICO1', PUB1_ARRIBA, 1, 'quintOut')
		doTweenY('sillasUp1', 'sillaspublico', SILLAS_ARRIBA, 1, 'quintOut')
	end
	if curStep == 1000 then
		setProperty('teatrofondo1.alpha', 0)
		setProperty('teatrofondoacto2.alpha', 1)
		setProperty('bolaspelota.alpha', 0)
	end
	if curStep == 1036 then
		playAnim('CORTINAS', 'abrir', true)
	end
	if curStep == 1041 then
		setProperty('CORTINAS.alpha', 0.01)
	end
	if curStep == 1044 then
		doTweenY('publico1Down', 'PUBLICO1', PUB1_ABAJO, 1, 'quintIn')
		doTweenY('sillasDown1', 'sillaspublico', SILLAS_ABAJO, 1, 'quintIn')
	end
	if curStep == 1719 then
		setProperty('teatrofondoacto2.alpha', 0)
		setProperty('teatrofondoacto3.alpha', 1)
		setProperty('elmejor.alpha', 1)
		setProperty('focos1.alpha', 0)
		setProperty('focosacto3.alpha', 1)
		setProperty('PUBLICO1.alpha', 0)
		setProperty('PUBLICO2.alpha', 1)
	end
	if curStep == 1784 then
		doTweenAlpha('elmejorOut', 'elmejor', 0, 0.8, 'linear')
	end
	if curStep == 1916 then
		setProperty('bolasangel.alpha', 1)
		doTweenY('angelDown', 'bolasangel', ANGEL_ABAJO, 1, 'quadInOut')
		playAnim('bolasangel', 'TODAENTERA', true)
	end
	if curStep == 2152 then
		setProperty('CORTINAS.alpha', 1)
		playAnim('CORTINAS', 'cerrar', true)
	end
	if curStep == 2166 then
		doTweenY('publico2Up', 'PUBLICO2', PUB2_ARRIBA, 0.5, 'quintOut')
		doTweenY('sillasUp2', 'sillaspublico', SILLAS_ARRIBA, 0.5, 'quintOut')
		playAnim('PUBLICO2', 'anim', true)
	end
	if curStep == 2330 then
		doTweenY('publico2Down', 'PUBLICO2', PUB2_ABAJO, 1, 'quintIn')
		doTweenY('sillasDown2', 'sillaspublico', SILLAS_ABAJO, 1, 'quintIn')
	end
end