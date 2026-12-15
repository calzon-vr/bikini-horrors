
makeLuaText('mis',nil,0,602,downscroll and 23 or 678)
setTextAlignment('mis','left')
setTextSize('mis',16)
setTextBorder('mis',0.7,'000000')
addLuaText('mis')

makeLuaText('scr',nil,0,825,downscroll and 23 or 678)
setTextAlignment('scr','left')
setTextSize('scr',16)
setTextBorder('scr',0.7,'000000')

setPropertyFromClass('backend.ClientPrefs','data.scoreZoom',false)
luaDebugMode=true
st= {{100,'S++','0xFF44FFFF'},{95,'S+','0xFF44FFFF'},{90,'S','0xFF44FFFF'},{85,'A','0xFF88FF44'},{80,'B','0xFFAAFF44'},{75,'C','0xFFFFFF44'},{70,'D','0xFFFFAA44'},{65,'E','0xFFFF8844'},{60,'F','0xFFFF4444'}}
runHaxeCode('game.updateIconsScale = ()->{}')

addLuaScript('haxe')

function onDestroy()
    setPropertyFromClass('backend.ClientPrefs', 'data.scoreZoom',og)
end
function onCreatePost()
addToGroup('uiGroup','scr')
addToGroup('uiGroup','mis')
setTextSize('scoreTxt',16)
setTextBorder('scoreTxt',0.7,'000000')
callMethod('scoreTxt.setPosition', {-163,getProperty('scoreTxt.y') + (downscroll and -116 or -3)})

for i = 0, getProperty('opponentStrums.length')-1 do
        setPropertyFromGroup('opponentStrums', i, 'useRGBShader', false)
    end   
for i = 0, getProperty('playerStrums.length')-1 do
        setPropertyFromGroup('playerStrums', i, 'useRGBShader', false)
    end

    for i = 0, getProperty('unspawnNotes.length') - 1 do
    if not getPropertyFromGroup('unspawnNotes', i, 'mustPress') then
    setPropertyFromGroup('unspawnNotes', i, 'rgbShader.enabled', false)
            end
    
                if getPropertyFromGroup('unspawnNotes', i, 'mustPress') then
        setPropertyFromGroup('unspawnNotes', i, 'rgbShader.enabled', false)
            end
    end    
    
y,h1,h2 = getProperty('healthBar.y'),getProperty('iconP1.height'),getProperty('iconP2.height')
setProperty('iconP1.y', y - h1/2.1)
setProperty('iconP2.y', y - h2/2.1)
setTextFont('scoreTxt','KrabbyPatty.otf')
setTextBorder('scoreTxt', 1, '000000')
setTextFont('scr','KrabbyPatty.otf')
setTextBorder('scr', 1, '000000')
setTextFont('mis','KrabbyPatty.otf')
setTextBorder('mis', 1, '000000')

setProperty('timeBar.visible', false)
setProperty('timeTxt.visible', false)
end

function onUpdateScore()
setTextString('mis','Misses:'..misses)
setTextString('scr','Score:'..score)
applyMarkups('scoreTxt', rating == 0 and 'Accuracy:-% - #[N/A]#' or 'Accuracy:'..gcs()..'% - #'..gsd('letter')..'#', rating == 0 and {'878787'} or {gsd('color')}, {'#'})
end
function gcs()
return math.floor(rating * 10000) / 100
end

function gsd(w)
for _,v in pairs(st) do
if gcs() >= v[1] then return w == 'letter' and v[2] or v[3] end
end
return "F"
end

function applyMarkups(z, b, q, s)
if #q ~= #s then return end
mk = ""
for i = 1, #q do
c = q[i]
if not c:match('0x') then c = '0xFF'..c end
mk=mk.."new FlxTextFormatMarkerPair(new FlxTextFormat("..c.."), '"..s[i].."')" .. (i == #q and "" or ",")
end
runHaxeCode([[
import flixel.text.FlxTextFormat;
import flixel.text.FlxTextFormatMarkerPair; 
]]..z..[[.applyMarkup("]]..b..[[",[]]..mk..[[]);
]])
end

oY=downscroll and 150 or 0
function onBeatHit()
setProperty('iconP1.origin.y', oY)
setProperty('iconP2.origin.y', oY)
end

function onUpdatePost(e)
setProperty('iconP1.origin.y',oY)
setProperty('iconP2.origin.y',oY)
l=boundTo(0.33*60*e,0,1)
scaleObject('iconP1',lerp(getProperty('iconP1.scale.x'),1,l),lerp(getProperty('iconP1.scale.y'),1,l),false)
scaleObject('iconP2',lerp(getProperty('iconP2.scale.x'),1,l),lerp(getProperty('iconP2.scale.y'),1,l),false)
end

function boundTo(v,min,max) return math.max(min,math.min(max,v)) end
function lerp(a,b,t) return a+(b-a)*t end