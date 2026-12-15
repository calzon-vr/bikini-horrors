local alt = {[0] = false, [1] = false, [2] = false}
local function parseLine(v)
    v = tostring(v or ''):lower()
    if v == 'bf' or v == 'boyfriend' or v == 'player' or v == '1' then return 1 end
    if v == 'gf' or v == 'girlfriend' or v == '2' then return 2 end
    return 0
end
local charNames = {[0] = 'dad', [1] = 'boyfriend', [2] = 'gf'}
local function isTrue(s)
    s = tostring(s or ''):lower():gsub('%s', '')
    return s == 'true' or s == '1'
end
function onEvent(name, value1, value2)
    if name == 'Alt Animation Toggle' then
        local first, second = tostring(value1 or ''):match('^([^,]*),?(.*)$')
        local line = parseLine(value2)
        alt[line] = isTrue(first)
        setProperty(charNames[line] .. '.idleSuffix', isTrue(second) and '-alt' or '')
    end
end
local function applyAlt(id, defaultLine)
    local line = defaultLine
    if getPropertyFromGroup('notes', id, 'gfNote') then line = 2 end
    if alt[line] then
        setPropertyFromGroup('notes', id, 'animSuffix', '-alt')
    end
end
function opponentNoteHitPre(id, direction, noteType, isSustainNote)
    applyAlt(id, 0)
end

function goodNoteHitPre(id, direction, noteType, isSustainNote)
    applyAlt(id, 1)
end