local hudZoom = 1

function onEvent(name, value1, value2)
    if name ~= 'Set Default Cam Zoom' then return end

    local zoom = tonumber(value1) or 1
    local cam = string.lower(value2 or '')

    if cam == 'camhud' or cam == 'hud' then
        hudZoom = zoom
    else
        -- camGame (por defecto)
        setProperty('defaultCamZoom', zoom)
    end
end

-- Psych tiene el zoom por defecto del HUD fijo en 1 (lerp hacia 1).
-- Corregimos el lerp nativo para que tienda a hudZoom en vez de 1.
function onUpdatePost(elapsed)
    if hudZoom == 1 or not getProperty('camZooming') then return end

    local decay = getProperty('camZoomingDecay') or 1
    local k = math.exp(-elapsed * 3.125 * decay * playbackRate)
    setProperty('camHUD.zoom', getProperty('camHUD.zoom') + (hudZoom - 1) * (1 - k))
end
