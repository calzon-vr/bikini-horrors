import flixel.FlxG;
import flixel.FlxSprite;
import flixel.util.FlxColor;

var selectedVersion:Int = -1;
var changedState:Bool = false;
var processed:Bool = false;

function create()
{
    var bg:FlxSprite = new FlxSprite();
    bg.makeGraphic(1280, 720, FlxColor.BLACK);
    add(bg);

    selectedVersion = -1;

    selectedVersion = FlxG.save.data.selectedVersion;

    trace("Saved selectedVersion: " + FlxG.save.data.selectedVersion);
    trace("Loaded selectedVersion: " + selectedVersion);

    processed = true;
}

function update(elapsed:Float)
{
    if (!processed){
        return;
    }

    if (changedState)
        return;

    changedState = true;

    switch (selectedVersion)
    {
        case 0:
            FlxG.switchState(new ModState("FreeplayV1"));

        case 1:
            FlxG.switchState(new ModState("FreeplayV2"));

        case 2:
            FlxG.switchState(new ModState("FreeplayV3"));

        case 3:
            FlxG.switchState(new ModState("ShopState"));

        default:
            trace("Invalid selectedVersion: " + selectedVersion);
            FlxG.switchState(new ModState("BHTitleState"));
    }
}