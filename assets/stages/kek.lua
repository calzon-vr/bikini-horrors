--les presento a mi suicidio,dialogue text de un port de amogus xdxdxdxd
local DIR = 'stages/geometry/'
local TEMP_GROOT = 'groot_spot'
local TEMP_KOMNI = 'komni_spot'
local PIX_X, PIX_Y = 115, 70
local AIS_Y = -1000
local aiNext = 'gemini'
local BACK_Y, FRONT_Y = {}, {}
local bobTags, pixBeatTags, pixAll = {}, {}, {}
local altBeat = 1
local bobsOn, pixelOn = false, false
local bds = {}
local chars = {}
local mirror = {dad = {}, bf = {}}
local singAnims = {'singLEFT', 'singDOWN', 'singUP', 'singRIGHT'}
local typing, typeText, typeIdx, typeTimer = false, '', 0, 0
local bounceT, lastHealth = 1, -1
local shake = {t = 0, i = 0}
local function jsonDecode(s)
	local pos = 1
	local parse
	local function skip() pos = s:find('[^ \t\r\n]', pos) or (#s + 1) end
	local function parseString()
		local out, j = {}, pos + 1
		while true do
			local c = s:sub(j, j)
			if c == '"' or c == '' then break end
			if c == '\\' then
				j = j + 1
				local n = s:sub(j, j)
				if n == 'n' then c = '\n' elseif n == 't' then c = '\t'
				elseif n == 'u' then c = '?' j = j + 4 else c = n end
			end
			out[#out + 1] = c
			j = j + 1
		end
		pos = j + 1
		return table.concat(out)
	end
	function parse()
		skip()
		local c = s:sub(pos, pos)
		if c == '{' then
			local t = {}
			pos = pos + 1
			skip()
			if s:sub(pos, pos) == '}' then pos = pos + 1 return t end
			while true do
				skip()
				local k = parseString()
				skip()
				pos = pos + 1
				t[k] = parse()
				skip()
				local d = s:sub(pos, pos)
				pos = pos + 1
				if d ~= ',' then break end
			end
			return t
		elseif c == '[' then
			local t = {}
			pos = pos + 1
			skip()
			if s:sub(pos, pos) == ']' then pos = pos + 1 return t end
			while true do
				t[#t + 1] = parse()
				skip()
				local d = s:sub(pos, pos)
				pos = pos + 1
				if d ~= ',' then break end
			end
			return t
		elseif c == '"' then
			return parseString()
		else
			local lit = s:match('^[%w%+%-%.]+', pos) or ''
			pos = pos + math.max(#lit, 1)
			if lit == 'true' then return true elseif lit == 'false' then return false end
			return tonumber(lit)
		end
	end
	return parse()
end
local EASE = {
	linear = function(t) return t end,
	quadInOut = function(t) if t < 0.5 then return 2 * t * t end return -1 + (4 - 2 * t) * t end,
	circOut = function(t) t = t - 1 return math.sqrt(1 - t * t) end
}
local tws = {}

local function tw(dur, ease, fn, done)
	tws[#tws + 1] = {t = 0, d = dur, e = EASE[ease] or EASE.linear, f = fn, done = done}
end
local function stepTweens(dt)
	for i = #tws, 1, -1 do
		local w = tws[i]
		w.t = w.t + dt
		local k = (w.t >= w.d) and 1 or (w.t / w.d)
		w.f(w.e(k))
		if k >= 1 then
			table.remove(tws, i)
			if w.done then w.done() end
		end
	end
end
local function newCam(z, sx, sy)
	return {z = z, sx = sx, sy = sy, shx = 0, shy = 0, objs = {}, by = {}}
end
local pixCam = newCam(2.7, -252.5, -140)
local ovCam = newCam(1, 0, 0)
local function place(cam, o, withScale)
	local z = cam.z
	setProperty(o.tag .. '.x', (o.tx + o.ex + o.dx - cam.sx * o.sf - 640) * z + 640 + cam.shx)
	setProperty(o.tag .. '.y', (o.ty + o.ey + o.dy - cam.sy * o.sf - 360) * z + 360 + cam.shy)
	if withScale then
		local k = o.s * z
		setProperty(o.tag .. '.scale.x', k)
		setProperty(o.tag .. '.scale.y', k)
	end
end
local function placeX(cam, o)
	setProperty(o.tag .. '.x', (o.tx + o.ex + o.dx - cam.sx * o.sf - 640) * cam.z + 640 + cam.shx)
end
local function layoutAll(cam, withScale)
	for _, o in ipairs(cam.objs) do place(cam, o, withScale) end
end
local function reg(cam, tag, tx, ty, s, sf)
	local o = {tag = tag, tx = tx, ty = ty, ex = 0, ey = 0, dx = 0, dy = 0, s = s or 1, sf = sf or 1}
	setProperty(tag .. '.origin.x', 0)
	setProperty(tag .. '.origin.y', 0)
	cam.objs[#cam.objs + 1] = o
	cam.by[tag] = o
	return o
end
local function unreg(cam, tag)
	cam.by[tag] = nil
	for i, o in ipairs(cam.objs) do
		if o.tag == tag then table.remove(cam.objs, i) break end
	end
end
local function A(name, prefix, fps, loop, idx)
	return {name = name, prefix = prefix or name, fps = fps or 24, loop = loop or false, idx = idx}
end
local function addAnims(tag, anims)
	for _, a in ipairs(anims) do
		if a.idx then addAnimationByIndices(tag, a.name, a.prefix, a.idx, a.fps, a.loop)
		else addAnimationByPrefix(tag, a.name, a.prefix, a.fps, a.loop) end
	end
end
local function pixHide(tag)
	setProperty(tag .. '.visible', false)
	setProperty(tag .. '.active', false)
end
local function sprite(tag, img, x, y, o)
	o = o or {}
	local anims = o.anims
	local base = DIR .. img
	if anims then makeAnimatedLuaSprite(tag, base, x, y) else makeLuaSprite(tag, base, x, y) end
	if anims then addAnims(tag, anims) end
	if o.vcam then
		place(o.vcam, reg(o.vcam, tag, x, y, o.scale or 1, o.sf), true)
	else
		if o.size then setGraphicSize(tag, o.size[1], o.size[2])
		elseif o.scale then scaleObject(tag, o.scale, o.scale) end
		if anims then
			local hx, hy = getProperty(tag .. '.offset.x'), getProperty(tag .. '.offset.y')
			for _, a in ipairs(anims) do addOffset(tag, a.name, hx, hy) end
		end
	end
	if o.aa == false then setProperty(tag .. '.antialiasing', false) end
	if type(o.scroll) == 'table' then setScrollFactor(tag, o.scroll[1], o.scroll[2])
	elseif o.scroll then setScrollFactor(tag, o.scroll, o.scroll) end
	if o.alpha then setProperty(tag .. '.alpha', o.alpha) end
	if o.flip then setProperty(tag .. '.flipX', true) end
	if o.visible == false then setProperty(tag .. '.visible', false) end
	if o.cam then setObjectCamera(tag, o.cam) end
	addLuaSprite(tag, o.front or false)
	if o.play then objectPlayAnimation(tag, o.play, true) end
	if o.vcam == pixCam then
		pixAll[#pixAll + 1] = tag
		pixHide(tag)
	end
end
local function setAlpha(list, a)
	for _, t in ipairs(list) do setProperty(t .. '.alpha', a) end
end
local function charPlay(tag, anim)
	local c = chars[tag]
	if not c or not c.anims[anim] then return end
	objectPlayAnimation(tag, anim, true)
	local off = c.off[anim] or {0, 0}
	if c.ob then
		c.ob.tx = c.bx - off[1] + c.fw * (1 - c.s) / 2
		c.ob.ty = c.by - off[2] + c.fh * (1 - c.s) / 2
		place(c.cam, c.ob, false)
	else
		setProperty(tag .. '.offset.x', off[1])
		setProperty(tag .. '.offset.y', off[2])
	end
end
local function charDance(tag)
	local c = chars[tag]
	if not c then return end
	if c.lr then
		c.step = not c.step
		charPlay(tag, c.step and 'danceRight' or 'danceLeft')
	else
		charPlay(tag, 'idle')
	end
end
local function luaChar(tag, name, x, y, o)
	o = o or {}
	local c = {anims = {}, off = {}, hold = 0, ex = o.scale or 1, bx = x, by = y, cam = o.vcam}
	chars[tag] = c

	local txt = getTextFromFile('characters/' .. name .. '.json')
	local j = (txt and txt ~= '') and jsonDecode(txt) or nil
	if not j or not j.image then
		makeLuaSprite(tag, nil, x, y)
		makeGraphic(tag, 1, 1, '000000')
		setProperty(tag .. '.alpha', 0)
		addLuaSprite(tag, o.front or false)
		return
	end
	makeAnimatedLuaSprite(tag, j.image, x, y)
	for _, a in ipairs(j.animations or {}) do
		local idx = a.indices
		if idx and #idx > 0 then
			addAnimationByIndices(tag, a.anim, a.name, table.concat(idx, ','), a.fps or 24, a.loop or false)
		else
			addAnimationByPrefix(tag, a.anim, a.name, a.fps or 24, a.loop or false)
		end
		local of = a.offsets or {0, 0}
		c.anims[a.anim] = true
		c.off[a.anim] = {(of[1] or 0) * c.ex, (of[2] or 0) * c.ex}
	end
	c.lr = c.anims['danceLeft'] and c.anims['danceRight']
	c.s = (j.scale or 1) * c.ex
	c.fw = getProperty(tag .. '.frameWidth')
	c.fh = getProperty(tag .. '.frameHeight')

	if (j.flip_x == true) ~= (o.player == true) then setProperty(tag .. '.flipX', true) end
	if j.no_antialiasing then setProperty(tag .. '.antialiasing', false) end

	if o.vcam then
		c.ob = reg(o.vcam, tag, x, y, c.s, 1)
		place(o.vcam, c.ob, true)
		pixAll[#pixAll + 1] = tag
	elseif c.s ~= 1 then
		scaleObject(tag, c.s, c.s, false)
	end
	if o.cam then setObjectCamera(tag, o.cam) end
	addLuaSprite(tag, o.front or false)
	if o.vcam then pixHide(tag) end

	charDance(tag)
end
local function backdrop(name, img, y, vel)
	local anims = {A('idle1', 'dance', 10, false, '0,1,2,3'), A('idle2', 'dance', 10, false, '4,5,6,7')}
	local bd = {vel = vel, off = 0, objs = {}}
	sprite(name .. 0, img, 0, y, {anims = anims, vcam = pixCam, aa = false, cam = 'hud'})
	bd.w = math.max(getProperty(name .. '0.frameWidth'), 1)
	local n = math.ceil(540 / bd.w) + 3
	for i = 1, n - 1 do
		sprite(name .. i, img, 0, y, {anims = anims, vcam = pixCam, aa = false, cam = 'hud'})
	end
	bd.x0 = math.floor(120 / bd.w) * bd.w - bd.w
	for i = 0, n - 1 do
		bd.objs[#bd.objs + 1] = pixCam.by[name .. i]
		pixBeatTags[#pixBeatTags + 1] = name .. i
	end
	bds[#bds + 1] = bd
end
local function mirrorAnim(side, anim)
	local hold = getSongPosition() + stepCrochet * 4.4
	for _, tag in ipairs(mirror[side]) do
		local c = chars[tag]
		if c then
			c.hold = hold
			charPlay(tag, anim)
		end
	end
end
local function setPixelVisible(v)
	for _, tag in ipairs(pixAll) do
		setProperty(tag .. '.visible', v)
		setProperty(tag .. '.active', v)
	end
	if v then
		setProperty('kasakuas.visible', false)
		setProperty('cutePhonk.visible', false)
	end
end
local function iavoi(anim)
	aiNext = anim
	setProperty('ais.y', AIS_Y)
	doTweenAlpha('aisOutA', 'ais', 0, 2, 'circIn')
	doTweenY('aisOutY', 'ais', AIS_Y + 150, 2, 'circIn')
end
local function startTyping(text)
	typeText, typeIdx, typeTimer = text or '', 0, 0
	typing = typeText ~= ''
	setTextString('dialogue', '')
end
local function nextIdx(s, i)
	local b = string.byte(s, i + 1)
	local len = 1
	if b and b >= 240 then len = 4 elseif b and b >= 224 then len = 3 elseif b and b >= 192 then len = 2 end
	return math.min(i + len, #s)
end
local function shakePix(intensity, dur)
	shake.t = dur
	shake.i = intensity
end
local function slide(cam, tag, field, delta, dur, done)
	local o = cam.by[tag]
	local from = o[field]
	tw(dur, 'linear', function(k)
		o[field] = from + delta * k
		place(cam, o, false)
	end, done)
end
function onCreate()
makeLuaSprite('overlayBg', nil, 0, 0)
	makeGraphic('overlayBg', 1280, 720, 'FFE8E8')
	setScrollFactor('overlayBg', 0, 0)
	setObjectCamera('overlayBg','camHUD')
	addLuaSprite('overlayBg', false) 
	sprite('skyBox', '1/skybox', -1987, -999, {scroll = 0.3, scale = 1.5})
	sprite('farClouds', '1/far_clouds', -2386, -1018, {scroll = 0.35, scale = 1.5})
	sprite('sun', '1/sun', -2600, -1818, {scroll = 0.4, scale = 1.5})
	sprite('farTrees', '1/far_trees', -1968, -948, {scroll = 0.38, scale = 1})
	sprite('nearClouds', '1/near_clouds', -1937, -2077, {scroll = 0.4, scale = 1})
	sprite('middleTrees', '1/middle_trees', -2813, -1060, {scroll = 0.4, scale = 1.5})
	sprite('nearTrees', '1/near_trees', -2617, -1088, {scroll = 0.43, scale = 1.4})	
	setProperty('skyBox.visible',false)
	setProperty('farClouds.visible',false)
	setProperty('nearClouds.visible',false)
	setProperty('middleTrees.visible',false)
	setProperty('farTrees.visible',false)
	setProperty('sun.visible',false)
	setProperty('nearTrees.visible',false)	
	for i = 0, 5 do
	local k = (i >= 3) and (5 - i) or i
	BACK_Y[i] = -1700 - k * 140
	local tag = 'phonk1_' .. i	
	sprite(tag, '1/phonk1', -2650 + 520 * i, BACK_Y[i] + 300, {scroll = {0.8, 1.2}, scale = 0.65, flip = (i <= 2), alpha = 0, visible = false,anims = {A('idle1', 'phonk1 dance', 24, false, '0,1,2,3,4,5'),A('idle2', 'phonk1 dance', 24, false, '6,7,8,9,10,11,12,13')}})
	bobTags[#bobTags + 1] = tag
	end	
	sprite('platform', '1/platform', -4160, -2583, {scale = 1.65})
	sprite('glow', 'bg', -1580, -1600, {scale = 1.2, alpha = 0, visible = false, front = false})
	sprite('ais', 'ais', -380, AIS_Y, {size = {650, 650}, alpha = 0, visible = false, front = true, play = 'claude',anims = {A('claude', nil, 24, true), A('meta', nil, 24, true),A('sora', nil, 24, true), A('gemini', nil, 24, true)}})
	for i = 0, 5 do
	local k = (i >= 3) and (5 - i) or i
	FRONT_Y[i] = -690 + k * 225
	local tag = 'phonk2_' .. i
	sprite(tag, '1/phonkbob2', -4080 + 610 * i, FRONT_Y[i], {scroll = {1.45, 1}, scale = 0.825, flip = (i >= 3), alpha = 0, visible = false, front = true,anims = {A('idle1', 'phonkbob2 dance', 24, false, '0,1,2,3,4,5'),A('idle2', 'phonkbob2 dance', 24, false, '6,7,8,9,10,11,12,13')}})
	bobTags[#bobTags + 1] = tag
	end
	makeLuaSprite('mult', nil, 0, 0)
	makeGraphic('mult', 1280, 720, 'FEC8D6')
	scaleObject('mult', 1 / 0.3, 1 / 0.3, false)
	setScrollFactor('mult', 0, 0)
	setBlendMode('mult', 'multiply')
	addLuaSprite('mult', true)
	makeLuaSprite('bgBlack', nil, 0, 0)
	makeGraphic('bgBlack', 1280, 720, '000000')
	scaleObject('bgBlack', 1 / 0.3, 1 / 0.3, false)
	setScrollFactor('bgBlack', 0, 0)
	setProperty('bgBlack.alpha', 0.75)
	sprite('sunset', '4/Bv', 0, 0, {visible = false, cam = 'hud'})
	screenCenter('sunset', 'xy')
	sprite('sunsetEnd', '4/sunset', getProperty('sunset.x') + 330, getProperty('sunset.y') + 310, {visible = false, cam = 'hud', play = 'sunset', anims = {A('sunset', 'sunset sunset', 24, true)}})

	luaChar('tempGroot', TEMP_GROOT, 100, -60, {scale = 0.375, cam = 'hud'})
	luaChar('tempKomni', TEMP_KOMNI, 650, 45, {scale = 0.375, cam = 'hud'})
	setProperty('tempGroot.alpha', 0)
	setProperty('tempKomni.alpha', 0)

	for i = 0, 1 do
		sprite('spot' .. i, 'fgucking fuck', 1280 - (1280 / (i + 1)), 0, {alpha = 0, cam = 'hud'})
	end
	sprite('banner', '4/banner1', 0, 0, {visible = false, cam = 'other', front = true})
	local V = pixCam
	backdrop('pbd1', '2/phonkbobs_bg', 100, 55)
	luaChar('pixelGroot', 'grootbob_pixel', 275, 180, {vcam = V, cam = 'hud'})
	luaChar('pixelKomni', 'komni_pixel', 425, 165, {vcam = V, cam = 'hud', player = true})
	backdrop('pbd2', '2/phonkbobs_fg', 260, -40)
	sprite('poop', '2/grootbob_text1', 157, 85, {vcam = V, aa = false, cam = 'hud'})
	makeLuaSprite('pixelBlack', nil, 0, 0)
	makeGraphic('pixelBlack', 1200, 600, '000000')
	reg(V, 'pixelBlack', 0, 0, 1, 0)
	setProperty('pixelBlack.alpha', 0)
	setObjectCamera('pixelBlack', 'hud')
	addLuaSprite('pixelBlack', false)
	pixAll[#pixAll + 1] = 'pixelBlack'
	pixHide('pixelBlack')
	sprite('pixSky', '3/trees', PIX_X, PIX_Y, {vcam = V, scale = 1.2, aa = false, alpha = 0, cam = 'hud'})
	luaChar('komniDate', 'komni_pixel_2', PIX_X + 35, PIX_Y - 5, {vcam = V, cam = 'hud', scale = 1.2})
	setProperty('komniDate.alpha', 0)
	sprite('kasakuas', '3/kasakuas', PIX_X + 30, PIX_Y + 70, {vcam = V, scale = 1.2, cam = 'hud'})
	sprite('cutePhonk', '3/Phonkbob_date', PIX_X + 240 + 225, PIX_Y + 77, {vcam = V, scale = 1.2, aa = false, cam = 'hud', play = 'idle',anims = {A('idle'), A('pose'), A('laugh'), A('eyes'), A('cry'), A('blush')}})
	chars['cutePhonk'] = {fw0 = getProperty('cutePhonk.frameWidth'), fh0 = getProperty('cutePhonk.frameHeight')}
	sprite('cuteGroot', '3/GROOT_date', PIX_X + 250, PIX_Y + 90, {vcam = V, scale = 1.2, aa = false, alpha = 0, cam = 'hud', play = 'angry',anims = {A('angry'), A('eyes'), A('laugh')}})
	sprite('borders', '3/top', PIX_X, PIX_Y, {vcam = V, scale = 1.2, aa = false, alpha = 0, cam = 'hud'})
	makeLuaText('dialogue', '', 950, 0, 0)
	setTextFont('dialogue', 'SASTUR.ttf')
	setTextSize('dialogue', 48)
	setTextAlignment('dialogue', 'left')
	setProperty('dialogue.antialiasing', false)
	setProperty('dialogue.alpha', 0)
	setObjectCamera('dialogue', 'hud')
	reg(V, 'dialogue', PIX_X + 80, PIX_Y + 220, 0.4, 1)
	place(V, V.by['dialogue'], true)
	addLuaText('dialogue')
	pixAll[#pixAll + 1] = 'dialogue'
	pixHide('dialogue')	
	sprite('bg4', '4/bg', -1650, -1500, {visible = false, front = true})
	local bx, by = getProperty('bg4.x'), getProperty('bg4.y')
	sprite('komni4', '4/komniF', bx + 720, by + 80, {visible = false, front = true, play = 'idle', anims = {A('idle', nil, 24, true)}})
	luaChar('kevin4', 'kevin_kek', bx + 450, by, {front = true})
	luaChar('groot4', 'groot_4', bx - 5, by + 315, {front = true})
	setProperty('kevin4.visible', false)
	setProperty('groot4.visible', false)
			setProperty('camGame.alpha', 0)
		setProperty('camHUD.alpha', 0)

end

function onCreatePost()
makeLuaSprite('watermark', DIR .. 'SASTER', 0, 0)
	setObjectCamera('watermark', 'camOther')
	setObjectOrder('watermark',1000)
	setProperty('watermark.x', screenWidth - getProperty('watermark.width') - 5)
	setProperty('watermark.y', screenHeight - getProperty('watermark.height') - 5)
	setProperty('watermark.alpha', 0.3)
	addLuaSprite('watermark', true)
		
setObjectOrder('ais', getObjectOrder('glow') + 1)
setObjectOrder('dialogue', getObjectOrder('borders') + 1)
	mirror.dad = {'tempGroot'}
	mirror.bf = {'tempKomni'}	
	makeLuaSprite('startBlack', nil, 0, 0)
	makeGraphic('startBlack', screenWidth, screenHeight, '000000')
	setScrollFactor('startBlack', 0, 0)
	setObjectCamera('startBlack', 'other')
	addLuaSprite('startBlack', true)
end
function onSongStart()
doTweenAlpha('startBlackFade', 'startBlack', 0, 1, 'linear')
end
function onUpdate(elapsed)
	if #tws > 0 then stepTweens(elapsed) end
	if typing then
		typeTimer = typeTimer + elapsed
		while typing and typeTimer >= 0.05 do
			typeTimer = typeTimer - 0.05
			typeIdx = nextIdx(typeText, typeIdx)
			setTextString('dialogue', string.sub(typeText, 1, typeIdx))
			if typeIdx >= #typeText then typing = false end
		end
	end

	if pixelOn then
		for _, bd in ipairs(bds) do
			bd.off = (bd.off + bd.vel * elapsed) % bd.w
			for i, o in ipairs(bd.objs) do
				o.tx = bd.x0 + (i - 1) * bd.w + bd.off
				placeX(pixCam, o)
			end
		end
		if bounceT < 0.3 then
			bounceT = bounceT + elapsed
			local d = 5 * math.max(0, 1 - bounceT / 0.3)
			pixCam.by['cuteGroot'].dy = d
			pixCam.by['cutePhonk'].dy = d
			place(pixCam, pixCam.by['cuteGroot'], false)
			place(pixCam, pixCam.by['cutePhonk'], false)
		end
		if shake.t > 0 then
			shake.t = shake.t - elapsed
			if shake.t <= 0 then
				pixCam.shx, pixCam.shy = 0, 0
			else
				local m = shake.i * pixCam.z
				pixCam.shx = (math.random() * 2 - 1) * m * 1280
				pixCam.shy = (math.random() * 2 - 1) * m * 720
			end
			layoutAll(pixCam, false)
		end
		if shadersEnabled then
			local h = getHealth()
			if h ~= lastHealth then
				lastHealth = h
				setShaderFloat('aura2', 'clipTop', 1 - h / 2)
			end
		end
	end
end
function onBeatHit()
	altBeat = -altBeat
	local suf = (altBeat == 1) and '1' or '2'
	if bobsOn then
		for _, t in ipairs(bobTags) do objectPlayAnimation(t, 'idle' .. suf, true) end
	end
	if pixelOn then
		for _, t in ipairs(pixBeatTags) do objectPlayAnimation(t, 'idle' .. suf, true) end
		bounceT = 0
	end
	if curBeat % 2 == 0 then
		local now = getSongPosition()
		for _, side in ipairs({'dad', 'bf'}) do
			for _, tag in ipairs(mirror[side]) do
				local c = chars[tag]
				if c and now >= c.hold then charDance(tag) end
			end
		end
	end
end
function opponentNoteHit(id, dir, noteType, isSustain)
	if noteType == 'GF Sing' then return end
	mirrorAnim('dad', singAnims[dir + 1])
end
function goodNoteHit(id, dir, noteType, isSustain)
	if noteType == 'GF Sing' then return end
	mirrorAnim('bf', singAnims[dir + 1])
end
function noteMiss(id, dir, noteType, isSustain)
	mirrorAnim('bf', singAnims[dir + 1] .. 'miss')
end
function onStepHit()
	if curStep == 144 then
		cameraFlash('camHUD', 'FFFFFF', 0.3, true)
		setObjectCamera('overlayBg', 'hud')
		setProperty('camHUD.alpha', 1)
		setProperty('camGame.alpha', 1)
		setProperty('tempGroot.alpha', 1)
		setProperty('tempKomni.alpha', 1)
		setAlpha({'spot0', 'spot1'}, 1)
	elseif curStep == 272 then
		cameraFlash('camHUD', 'FFFFFF', 0.6, true)
		doTweenAlpha('bgBlackA', 'bgBlack', 0, 0.3, 'linear')
		removeLuaSprite('overlayBg')
		setAlpha({'spot0', 'spot1'}, 0)
		removeLuaSprite('tempGroot')
		removeLuaSprite('tempKomni')
	setProperty('skyBox.visible',true)
setProperty('nearClouds.visible',true)
	setProperty('farClouds.visible',true)
	setProperty('middleTrees.visible',true)
	setProperty('farTrees.visible',true)
	setProperty('sun.visible',true)
	setProperty('nearTrees.visible',true)
	elseif curStep == 656 then
		cameraFlash('camGame', 'FFFFFF', 0.6, true)
		bobsOn = true
		for i = 0, 5 do
			for _, t in ipairs({'phonk1_' .. i, 'phonk2_' .. i}) do
				setProperty(t .. '.visible', true)
				setProperty(t .. '.active', true)
			end
			doTweenAlpha('bbA' .. i, 'phonk1_' .. i, 1, 1.3, 'quintOut')
			doTweenY('bbY' .. i, 'phonk1_' .. i, BACK_Y[i], 1.3, 'quintOut')
			setProperty('phonk2_' .. i .. '.alpha', 1)
		end
		cancelTween('bgBlackA')
		setProperty('bgBlack.alpha', 0.5)
		addLuaSprite('bgBlack', false)
		setObjectOrder('bgBlack', getObjectOrder('phonk1_0'))
	elseif curStep == 944 then
		for i = 0, 5 do
			doTweenAlpha('bbA' .. i, 'phonk1_' .. i, 0, 1.3, 'quintIn')
			doTweenY('bbY' .. i, 'phonk1_' .. i, BACK_Y[i] + 300, 1.3, 'quintIn')
			doTweenAlpha('fbA' .. i, 'phonk2_' .. i, 0, 1.3, 'quintIn')
			doTweenY('fbY' .. i, 'phonk2_' .. i, FRONT_Y[i] + 300, 1.3, 'quintIn')
		end
		doTweenAlpha('bgBlackA', 'bgBlack', 0, 2, 'linear')
		runTimer('bobsOff', 1.4)
	elseif curStep == 1190 then
		setObjectOrder('bgBlack', getProperty('members.length'))
		doTweenAlpha('bgBlackA', 'bgBlack', 1, 1, 'linear')
	elseif curStep == 1208 then
	removeLuaSprite('skyBox')
	removeLuaSprite('platform')
	removeLuaSprite('farClouds')
	removeLuaSprite('middleTrees')
	removeLuaSprite('farTrees')
	removeLuaSprite('sun')
	removeLuaSprite('nearClouds')
	removeLuaSprite('nearTrees')
	setProperty('dadGroup.visible',true)
	setProperty('boyfriendGroup.visible',false)
		cancelTween('bgBlackA')
		doTweenAlpha('bgBlackA', 'bgBlack', 0, 1, 'linear')
		setProperty('glow.visible', true)
		setProperty('glow.alpha', 1)
		setProperty('ais.visible', true)
		iavoi('gemini')
	elseif curStep == 1270 then
		iavoi('meta')
	elseif curStep == 1336 then
		iavoi('claude')
	elseif curStep == 1430 then
		iavoi('sora')
	elseif curStep == 1488 then
		setProperty('ais.y', AIS_Y)
		doTweenAlpha('aisEndA', 'ais', 0, 2, 'circIn')
		doTweenY('aisEndY', 'ais', AIS_Y + 150, 2, 'circIn')
	elseif curStep == 1510 then
		doTweenAlpha('bgBlackA', 'bgBlack', 1, 1, 'linear')
	elseif curStep == 1520 then
		pixelOn = true
		setPixelVisible(true)
		layoutAll(pixCam, true)
		setProperty('dadGroup.visible', false)
		removeLuaSprite('ais')
		removeLuaSprite('glow')
		mirror.dad = {'tempGroot', 'pixelGroot'}
		mirror.bf = {'tempKomni', 'pixelKomni', 'komniDate'}
		setProperty('healthBar.visible', false)
		setProperty('iconP1.visible', false)
		setProperty('iconP2.visible', false)
		for i = 0, 3 do
			setPropertyFromGroup('opponentStrums', i, 'x', getPropertyFromGroup('opponentStrums', i, 'x') - 720)
		end
		cameraFlash('camHUD', 'FFFFFF', 0.8, true)
	elseif curStep == 1648 then
		tw(2, 'quadInOut', function(k)
			pixCam.z = 2.7 + (2.4 - 2.7) * k
			layoutAll(pixCam, true) end)
		for _, t in ipairs({'pixelBlack', 'pixSky', 'komniDate', 'borders', 'dialogue', 'cuteGroot'}) do
			doTweenAlpha('dater_' .. t, t, 1, 2, 'linear')
		end
	elseif curStep == 1744 then
		objectPlayAnimation('cuteGroot', 'laugh', true)
	elseif curStep == 1800 then
		runTimer('phonkShow', 0.1)
		slide(pixCam, 'cutePhonk', 'tx', -225, 0.25, function()
			shakePix(0.005, 0.12)
			objectPlayAnimation('cuteGroot', 'eyes', true)
			slide(pixCam, 'cuteGroot', 'tx', -190, 0.25, function()
				setProperty('cuteGroot.visible', false)
			end)
		end)
	elseif curStep == 2080 then
		setProperty('kasakuas.visible', true)
		slide(pixCam, 'kasakuas', 'tx', 80, 0.075, function()
			shakePix(0.005, 0.1)
			objectPlayAnimation('cutePhonk', 'eyes', false)
			setProperty('cuteGroot.flipX', true)
			objectPlayAnimation('cuteGroot', 'eyes', false)
			slide(pixCam, 'cuteGroot', 'tx', 130, 0.1, function()
				setProperty('cuteGroot.visible', false)
			end)
		end)
	elseif curStep == 2096 then
		pixelOn = false
		setPixelVisible(false)
		mirror.dad = {'groot4'}
		mirror.bf = {'kevin4'}
		for _, t in ipairs({'bg4', 'komni4', 'kevin4', 'groot4'}) do
			setProperty(t .. '.visible', true)
		end
		ovCam.z = 1.1
		reg(ovCam, 'banner', 0, 0, 1, 0)
		place(ovCam, ovCam.by['banner'], true)
		setProperty('banner.visible', true)
		tw(1, 'circOut', function(k)
			ovCam.z = 1.1 - 0.1 * k
			layoutAll(ovCam, true)	end)
		setProperty('camHUD.visible', false)
		runTimer('vidDelay', 1.8)
	elseif curStep == 2448 then
		ovCam.z = 1.3
		reg(ovCam, 'sunset', getProperty('sunset.x'), getProperty('sunset.y'), 1, 0)
		reg(ovCam, 'sunsetEnd', getProperty('sunsetEnd.x'), getProperty('sunsetEnd.y'), 1, 0)
		layoutAll(ovCam, true)
		setProperty('sunset.visible', true)
		for _, t in ipairs({'bg4', 'komni4', 'kevin4', 'groot4'}) do
			setProperty(t .. '.visible', false)
		end
		setProperty('sunsetEnd.visible', true)
		tws = {}
		tw((stepCrochet / 1000) * 256, 'linear', function(k)
			ovCam.z = 1.3 - 0.3 * k
			layoutAll(ovCam, true)
		end)
		cameraFlash('camHUD', 'FFFFFF', 0.5, true)
		loadGraphic('watermark', DIR .. 'KEVIN')
		setProperty('watermark.x', screenWidth - getProperty('watermark.width') - 5)
		setProperty('watermark.y', screenHeight - getProperty('watermark.height') - 5)
	elseif curStep == 2704 then
		unreg(ovCam, 'banner')
		loadGraphic('banner', DIR .. '4/banner2')
		setGraphicSize('banner', 1280, 720)
		screenCenter('banner', 'xy')
		setProperty('banner.alpha', 1)
		setObjectCamera('banner', 'hud')
		cameraFlash('camHUD', 'FFFFFF', 0.2, true)
		runTimer('fadeEnd', 4)
		doTweenAlpha('endHud', 'camHUD', 0, 3, 'linear')
		doTweenAlpha('endSunset', 'sunset', 0, 3, 'linear')
		doTweenAlpha('endSun', 'sunsetEnd', 0, 3, 'linear')
	elseif curStep == 2758 then
		playSound('FUCK', 1)
	end
end
function onTweenCompleted(tag)
	if tag == 'startBlackFade' then
		removeLuaSprite('startBlack', true)
	elseif tag == 'aisOutY' then
		objectPlayAnimation('ais', aiNext, true)
		setProperty('ais.y', AIS_Y - 150)
		doTweenAlpha('aisInA', 'ais', 1, 2, 'quadOut')
		doTweenY('aisInY', 'ais', AIS_Y, 2, 'quadOut')
	end
end
function onTimerCompleted(tag)
	if tag == 'phonkShow' then
		setProperty('cutePhonk.visible', true)
	elseif tag == 'bobsOff' then
		bobsOn = false
		for i = 0, 5 do
			for _, t in ipairs({'phonk1_' .. i, 'phonk2_' .. i}) do
				setProperty(t .. '.visible', false)
				setProperty(t .. '.active', false)
			end
		end
	elseif tag == 'vidDelay' then
		doTweenAlpha('bannerA', 'banner', 0, 1, 'linear')
		runTimer('bgBlkDelay', 0.5)
		setProperty('camHUD.visible', true)
		setProperty('camHUD.alpha', 0)
		runTimer('hudInDelay', 1)
	elseif tag == 'bgBlkDelay' then
		doTweenAlpha('bgBlackA', 'bgBlack', 0, 1, 'linear')
	elseif tag == 'hudInDelay' then
		doTweenAlpha('hudIn', 'camHUD', 1, 1, 'linear')
	elseif tag == 'fadeEnd' then
		cameraFade('camOther', '000000', 2, false)
	end
end
function onEvent(name, value1, value2)
	if name == 'WHO' then
		startTyping(value1)
		if value2 and value2 ~= '' then
			objectPlayAnimation('cutePhonk', value2, false)
		end
		local o = pixCam.by['cutePhonk']
		local c = chars['cutePhonk']
		o.ex = (c.fw0 - getProperty('cutePhonk.frameWidth')) / 2
		o.ey = (c.fh0 - getProperty('cutePhonk.frameHeight')) / 2 + ((value2 == 'laugh') and 5 or 0)
		place(pixCam, o, false)
		if value1 == '' then
			setProperty('cuteGroot.visible', true)
			objectPlayAnimation('cuteGroot', 'laugh', true)
			slide(pixCam, 'cuteGroot', 'tx', 120, 0.2, function()
				slide(pixCam, 'cutePhonk', 'tx', 60, 0.09)
			end)
		end
	end
end
