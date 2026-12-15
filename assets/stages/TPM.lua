local DIR = 'stages/TPM/'
local LOOP_PREFIX = ''
local PUTOACIDO_Y = 756
local PUTOACIDO_DESPLAZ = 1730
local CRANEO_Y = 776
local CRANEO_X = -151
local ROPES = {'rope1', 'rope2', 'rope3', 'rope4'}
local HANGERS = {'tammy', 'temmy', 'timmy', 'tommy'}
local ESCENA = {'putofondo', 'putoacido', 'putopuente', 'gradiente'}
local alt = {
	tammy = {anim = 'blink', playing = false},
	temmy = {anim = 'look', playing = false},
	tommy = {anim = 'struggle', playing = false}
}
local craneoOn = true
local craneoT = 0
local gradOn = false
local gradT = 0
local gradA0 = 0.6
local shadersOn = true

local function detectarShaders()
	if shadersEnabled ~= nil then return shadersEnabled end
	local v = getPropertyFromClass('ClientPrefs', 'shaders')
	if v == nil then v = getPropertyFromClass('ClientPrefs', 'data.shaders') end
	return v ~= false
end

local function setAlpha(list, a)
	for _, tag in ipairs(list) do
		setProperty(tag .. '.alpha', a)
	end
end
local function sprite(tag, img, x, y, o)
	o = o or {}
	local base = DIR .. img
	local anims = o.anims
	local play = o.play

	if o.loopAll and checkFileExists('images/' .. base .. '.xml') then
		anims = {{'loop', LOOP_PREFIX, true}}
		play = 'loop'
	end

	if anims then
		makeAnimatedLuaSprite(tag, base, x, y)
		for _, a in ipairs(anims) do
			addAnimationByPrefix(tag, a[1], a[2], 24, a[3])
		end
	else
		makeLuaSprite(tag, base, x, y)
	end

	if o.scale then scaleObject(tag, o.scale, o.scale) end
	if anims then
		local hx = getProperty(tag .. '.offset.x')
		local hy = getProperty(tag .. '.offset.y')
		for _, a in ipairs(anims) do
			addOffset(tag, a[1], hx + (a[4] or 0), hy + (a[5] or 0))
		end
	end

	if o.aa == false then setProperty(tag .. '.antialiasing', false) end
	if o.scroll then setScrollFactor(tag, o.scroll, o.scroll) end
	if o.alpha then setProperty(tag .. '.alpha', o.alpha) end
	if o.angle then setProperty(tag .. '.angle', o.angle) end

	addLuaSprite(tag, o.front or false)
	if play then objectPlayAnimation(tag, play, true) end
end

local function putaMierda(activar)
	if activar then
		gradOn = true
		gradT = 0
		gradA0 = getProperty('gradiente.alpha')
	else
		gradOn = false
	end
end

function onCreate()
setProperty('skipCountdown',true)
	makeLuaSprite('green', nil, 0, 0)
	makeGraphic('green', 1280, 720, '197800')
	setScrollFactor('green', 0, 0)
	scaleObject('green', 5, 5, false)
	addLuaSprite('green', false)

	sprite('putofondo', 'putofondo', -103, -50, {scroll = 0.8, scale = 0.6})
	sprite('putoacido', 'putoacido', -251, PUTOACIDO_Y, {scroll = 0.8, scale = 0.8, loopAll = true})
	sprite('putocraneo', 'putocraneo', CRANEO_X, CRANEO_Y, {scroll = 0.8, scale = 0.5, aa = false, play = 'idle',anims = {{'idle', 'idle', true}}})
	sprite('putopuente', 'putopuente', 50, -130, {scale = 0.6, aa = false})
	
	local ropeX = {841, 1129, 1408, 1644, 1864}
	local ropeY = {57, 52, 68, 53, 63}
	for i = 1, 5 do
		sprite('rope' .. i, 'rope', ropeX[i], ropeY[i], {scroll = 0.9, scale = 0.8, aa = false, play = 'idle',anims = {{'idle', 'normal', true}, {'broke', 'broke', false}}})
	end
	sprite('tammy', 'tammy', 776, 401, {scroll = 0.9, scale = 0.8, aa = false, angle = 180, play = 'idle',anims = {{'idle', 'idle', true}, {'blink', 'blink', false, 4, 0}}})
	sprite('temmy', 'temmy', 1059, 409, {scroll = 0.9, scale = 0.8, aa = false, angle = 180, play = 'idle',anims = {{'idle', 'idle', true}, {'look', 'look', false}}})
	sprite('timmy', 'timmy', 1332, 402, {scroll = 0.9, scale = 0.8, aa = false, angle = 180, play = 'idle',anims = {{'idle', 'idle', true}}})
	sprite('tommy', 'tommy', 1557 , 399, {scroll = 0.9, scale = 0.8, aa = false, angle = 180, play = 'idle',anims = {{'struggle', 'struggle', true}}})
	sprite('taeounny', 'TAEIOUNNY_KENNY', 1748, 399, {scroll = 0.9, scale = 0.8, aa = false, angle = 180, play = 'idle', alpha = 0,anims = {{'idle', 'idle', true}}})
	sprite('castigador', 'castigador', 2001, 785, {aa = false, alpha = 0})
	sprite('gradiente', 'gradiente', 200, 100, {scale = 1.3, alpha = 0.6, front = true})
	setProperty('rope5.alpha', 0)
end

function onCreatePost()
	makeLuaSprite('blackOverlay', nil, 0, 0)
	makeGraphic('blackOverlay', screenWidth, screenHeight, '000000')
	setScrollFactor('blackOverlay', 0, 0)
	setObjectCamera('blackOverlay', 'camOther')
	addLuaSprite('blackOverlay', true)

	setProperty('gf.alpha', 0)
	shadersOn = detectarShaders()
	if shadersOn then
		initLuaShader('SolidColor')
	end

	for tag, _ in pairs(alt) do
		runTimer('alt_' .. tag, getRandomFloat(5, 15))
	end
end

function onSongStart()
	removeLuaSprite('blackOverlay', true)
end

function onTimerCompleted(tag)
	if string.sub(tag, 1, 4) == 'alt_' then
		local name = string.sub(tag, 5)
		objectPlayAnimation(name, alt[name].anim, true)
		alt[name].playing = true
	end
end

function onUpdate(elapsed)
	for tag, s in pairs(alt) do
		if s.playing and getProperty(tag .. '.animation.curAnim.finished') then
			s.playing = false
			objectPlayAnimation(tag, 'idle', true)
			runTimer('alt_' .. tag, getRandomFloat(5, 15))
		end
	end
	if craneoOn then
		craneoT = craneoT + elapsed
		setProperty('putocraneo.y', CRANEO_Y + 2.5 * (1 - math.cos(2 * math.pi * craneoT / 0.6)))
	end
	if gradOn then
		gradT = gradT + elapsed
		local k = 0.5 * (1 - math.cos(2 * math.pi * gradT / 2.2))
		setProperty('gradiente.alpha', gradA0 + (0.4 - gradA0) * k)
	end
end

function onStepHit()
	if curStep == 1 then
		setProperty('camGame.angle', 180)
		setProperty('putoacido.y', PUTOACIDO_Y + PUTOACIDO_DESPLAZ)
	end

	if curStep == 2 then
		putaMierda(true)
	end

	if curStep == 32 then
		doTweenAngle('camGameAngle', 'camGame', 0, 1.8, 'smootherStepInOut')
		doTweenY('putoacidoUp', 'putoacido', PUTOACIDO_Y, 4.2, 'quintOut')
	end

	if curStep == 576 then
		doTweenX('craneoX', 'putocraneo', CRANEO_X + 2480, 35, 'linear')
	end

	if curStep == 1024 then
		for i = 1, 5 do
			objectPlayAnimation('rope' .. i, 'broke', true)
		end
		setAlpha(HANGERS, 0)
	end

	if curStep == 1372 then
		setProperty('taeounny.alpha', 1)
		setProperty('rope5.alpha', 1)
	end

	if curStep == 1404 then
		setProperty('taeounny.alpha', 0)
		setProperty('rope5.alpha', 0)
	end

	if curStep == 1424 then
		putaMierda(false)
		craneoOn = false
		setAlpha(ESCENA, 0)
		setProperty('putocraneo.alpha', 0)
		setAlpha(ROPES, 0)
	end

	if curStep == 1680 then
		setProperty('boyfriend.alpha', 0)
		setProperty('dad.alpha', 0)

		setProperty('dad.x', getProperty('dad.x') + 230)
		setProperty('boyfriend.x', getProperty('boyfriend.x') - 230)

		if shadersOn then
			setSpriteShader('dad', 'SolidColor')
			setShaderFloatArray('dad', 'tintColor', {1.0, 0.0, 0.0})

			setSpriteShader('boyfriend', 'SolidColor')
			setShaderFloatArray('boyfriend', 'tintColor', {1.0, 1.0, 0.0})

			setSpriteShader('gf', 'SolidColor')
			setShaderFloatArray('gf', 'tintColor', {0.0, 1.0, 0.0})
		end
		setProperty('green.color', getColorFromHex('197800'))
		doTweenColor('greenBlack', 'green', '000000', 0.05, 'linear')
	end

	if curStep == 1681 then
		doTweenAlpha('dadFade', 'dad', 1, 1, 'linear')
	end

	if curStep == 1798 then
		for i = 0, getProperty('strumLineNotes.length') - 1 do
			noteTweenAlpha('strumFade' .. i, i, 1, 0.3, 'linear')
		end
	end

	if curStep == 1808 then
		doTweenAlpha('bfFade', 'boyfriend', 1, 1, 'linear')
	end

	if curStep == 1872 then
		doTweenAlpha('gfFade', 'gf', 1, 7, 'linear')
	end

	if curStep == 1932 then
		doTweenColor('greenRed', 'green', 'FF0000', 0.3, 'linear')
	end

	if curStep == 2064 then
		setProperty('green.alpha', 0)
		setAlpha(ESCENA, 1)
		setAlpha(ROPES, 1)
		putaMierda(true) 
		if shadersOn then
			removeSpriteShader('dad')
			removeSpriteShader('boyfriend')
			removeSpriteShader('gf')
		end

		setProperty('gf.alpha', 0)
	end

	if curStep == 2466 then
		setProperty('castigador.alpha', 1)
	end

	if curStep == 2480 then
		putaMierda(false)
		setAlpha(ESCENA, 0)
		setProperty('boyfriend.alpha', 0)
		setProperty('dad.alpha', 0)
		setProperty('castigador.alpha', 0)
		setAlpha(ROPES, 0)
		setAlpha(HANGERS, 0)
	end
end
