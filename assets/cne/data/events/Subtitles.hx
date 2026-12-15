// Script by bctix (Modificado para Subtítulos Instantáneos)
import flixel.text.FlxTextBorderStyle;
import flixel.text.FlxTextFormatMarkerPair;
import flixel.text.FlxTextFormat;
import flixel.text.FlxText.FlxTextAlign;

var lyricsConfig = {
    xOffset: 0,
    yOffset: 0,
    color: FlxColor.WHITE,
    borderColor: FlxColor.BLACK,
    font: "Roboto-Regular",
    size: 34,
    borderSize: 2
}

var textGroup:FlxTypedGroup;

function create()
{
    textGroup = new FlxTypedGroup();
    add(textGroup);
}

function onEvent(eventEvent) {
    if(eventEvent.event.name != "Subtitles") return;
    
    switch(eventEvent.event.params[0]) {
        case "Add Text":
            addText(eventEvent.event.params[1]);

        case "Force remove all text":
            killText();

        case "Set Color":
            lyricsConfig.color = eventEvent.event.params[2];

        case "Set Border Color":
            lyricsConfig.borderColor = eventEvent.event.params[2];

        case "Set Font":
            lyricsConfig.font = eventEvent.event.params[1];

        case "Set Size":
            lyricsConfig.size = eventEvent.event.params[1];

        case "Change text offset":
            lyricsConfig.xOffset = Std.int(eventEvent.event.params[1].split(",")[0]);
            lyricsConfig.yOffset = Std.int(eventEvent.event.params[1].split(",")[1]);
    }
}

function addText(setText)
{
    // Borra y destruye instantáneamente cualquier subtítulo anterior
    for(i in textGroup.members.copy())
    {
        if(i != null)
        {
            textGroup.remove(i, true);
            i.destroy();
        }
    }
    
    // Crear el nuevo subtítulo
    var text = new FlxText(0, 550);
    text.setFormat(getFont(), lyricsConfig.size, lyricsConfig.color, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, lyricsConfig.borderColor);
    text.borderSize = lyricsConfig.borderSize;
    text.text = setText;
    text.screenCenter(FlxAxes.X);
    text.x += lyricsConfig.xOffset;
    text.y += lyricsConfig.yOffset;
    text.cameras = [camHUD];
    textGroup.add(text);
}

function getFont()
{
    if(StringTools.endsWith(lyricsConfig.font, ".ttf") || StringTools.endsWith(lyricsConfig.font, ".otf"))
        return Paths.font(lyricsConfig.font);

    if(Assets.exists(Paths.font(lyricsConfig.font) + ".ttf"))
        return Paths.font(lyricsConfig.font) + ".ttf";

    if(Assets.exists(Paths.font(lyricsConfig.font) + ".otf"))
        return Paths.font(lyricsConfig.font) + ".otf";
        
    return Paths.font("Roboto-Regular");
}

function killText()
{
    for(i in textGroup.members.copy())
    {
        if(i != null)
        {
            textGroup.remove(i, true);
            i.destroy();
        }
    }
}