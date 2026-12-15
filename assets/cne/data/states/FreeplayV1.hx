import BaseFreeplay;
import flixel.text.FlxText;
import flixel.text.FlxTextBorderStyle;
import flixel.util.FlxColor;
import flixel.text.FlxTextAlign;
import flixel.text.FlxTextBorderStyle;
import flixel.util.FlxColor;

var baseFree:BaseFreeplay;

var group:FlxSpriteGroup = new FlxSpriteGroup();

var angleVelocity:Float = 0;
var stiffness:Float = 0.1;
var damping:Float = 0.82;
var targetAngle:Float = 0;

var shakeStrength:Float = 0;
var groupDefaultY:Float = 0;

//Song exclusives
var fevilMode:Bool = false;

var unheardMode:Bool = false;
var unheardSong;

var blackOverlay;
var whiteBg;

//for megamortalmadness

var isMMM:Bool = false;
var mmmSpeedX:Float = 200;
var mmmSpeedY:Float = 200;
var mmmHue:Float = 0;

function postCreate()
{
    baseFree = new BaseFreeplay(this,1);
    baseFree.music="freeplay";
    baseFree.playSong();
    //Data for songs
    baseFree.songMixes = [
        "infinete" => ["infinete", "infinete-es-mix"]
    ];

    baseFree.songCutscenes = [
        "pool-parti" => "pizza_tower",
        "for-you-someday" => "for-you-someday",
        "Fertility" => "fertility-5",
        "kaka" => "vent-art"
    ];

    whiteBg = new FlxSprite();
    whiteBg.makeGraphic(1280, 720, FlxColor.WHITE);
    whiteBg.scrollFactor.set(0, 0);
    whiteBg.alpha = 0;
    add(whiteBg);
    
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 0;

    createBG();

    //initialize the baseFreeplay

    baseFree.createEyes();
    baseFree.createUI();
    //add items to the group
    group.add(signSprite);
    group.add(baseFree.songTitle);
    for (cover in baseFree.covers){
        group.add(cover);
    }
    group.add(baseFree.border);

    //gotta set the callback or else...
    baseFree.onSelectionChanged = onSelectionChanged;

    baseFree.changeSelection(0);
    add(blackOverlay);

    var targetTexts:Array = [baseFree.songScore, baseFree.songMiss, baseFree.songAcc];

    var i:Int = 0;
    for (target in targetTexts){
        target.alignment = FlxTextAlign.RIGHT;
        target.color = FlxColor.WHITE;
        target.borderStyle = FlxTextBorderStyle.OUTLINE;
        target.borderColor = FlxColor.BLACK;
        target.borderSize = 2;
        target.font = baseFree.songTitle.font;
        target.size = 18;
        target.y = 10 + i * 25;
        target.x = -10;
        i++;
    }
    baseFree.songTitle.borderStyle = FlxTextBorderStyle.SHADOW;
    baseFree.songTitle.borderSize = 1;
    baseFree.songTitle.borderColor = FlxColor.BLACK;
}

function update(elapsed:Float)
{
    baseFree.update(elapsed);
    shakeStrength *= 0.99;

    //sign physics update

    group.y += (groupDefaultY - group.y) * elapsed * 15;

    var displacement = group.angle - targetAngle;

    var springForce = -stiffness * displacement;

    angleVelocity += springForce;

    angleVelocity *= damping;

    group.angle += angleVelocity;

    //Megamortal update
    updateMMM(elapsed);
}

function onSelectionChanged(change:Int)
{
    //shake the sign
    shakeStrength += 1.05;
    //sounds
    FlxG.sound.play(
        Paths.sound(
            "chains" + FlxG.random.int(1,4)
        ),
        2
    );

    group.y = groupDefaultY + 15 + ((shakeStrength-1)*10);
    angleVelocity += change * shakeStrength;

    //song specials
    updateSongModes();
}


function updateSongModes()
{
    var selectedName = baseFree.songs[baseFree.curSelected].name.toLowerCase();

    if (selectedName == "unheard")
    {
        if (unheardSong == null){
        unheardSong = FlxG.sound.play(Paths.music('unheard_fp'), 0.2, true);
        }
        FlxTween.tween(unheardSong, {volume:0.2}, 2);
        
        unheardMode = true;
        FlxG.sound.music.volume = 0;

        whiteBg.alpha = 1;
        blackOverlay.alpha = 1;
        FlxTween.tween(blackOverlay, {alpha:0}, 2);

        bgSprite.alpha = 0;
        boatSprite.alpha = 0;
    }
    else if (unheardMode)
    {
            if (unheardSong != null){
                FlxTween.cancelTweensOf(unheardSong);
                unheardSong.volume = 0;
                unheardSong = null;
            }
            FlxTween.cancelTweensOf(blackOverlay);
            blackOverlay.alpha = 0;
            whiteBg.alpha = 0;
            unheardMode = false;
            FlxG.sound.music.volume = 1.0;
            bgSprite.alpha = 1;
            boatSprite.alpha = 1;
    }

    if (selectedName == "f-is-for-fevil")
    {
        fevilMode = true;

        FlxG.sound.music.volume = 0;

        bgSprite.alpha = 0;
        boatSprite.alpha = 0;
    }
    else if (fevilMode)
    {
        fevilMode = false;

        FlxG.sound.music.volume = 1;

        bgSprite.alpha = 1;
        boatSprite.alpha = 1;
    }
}

function updateMMM(elapsed:Float)
{
    if (
        baseFree.songTitle.text
        != "< MEGA MORTAL MADNESS >"
    )
    {
        if (isMMM)
        {
            isMMM = false;

            baseFree.songTitle.color =
                0xFF592004;
        }

        return;
    }

    isMMM = true;

    mmmHue += elapsed * 100;

    if (mmmHue > 360)
        mmmHue = 0;

    baseFree.songTitle.color =
        FlxColor.fromHSB(
            mmmHue,
            1,
            1
        );
}

function createBG()
{
    bgSprite = new FlxSprite(-95, -430);
    bgSprite.loadGraphic(Paths.image("states/freeplay/bg"));
    bgSprite.scale.set(0.3, 0.3);
    bgSprite.updateHitbox();
    add(bgSprite);

    boatSprite = new FlxSprite(-100, -430);
    boatSprite.loadGraphic(Paths.image("states/freeplay/boat"));
    boatSprite.scale.set(0.3, 0.3);
    boatSprite.updateHitbox();
    add(boatSprite);

    signSprite = new FlxSprite(50, -150);
    signSprite.loadGraphic(Paths.image("states/freeplay/sign"));
    signSprite.scale.set(0.3, 0.3);
    signSprite.updateHitbox();
    add(signSprite);

    border = new FlxSprite();
    border.makeGraphic(1,1,0xFF532A14);
    add(border);
}

