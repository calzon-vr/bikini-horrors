// --- Script By Santuu_144👀 --- //
import Std;
import flixel.group.FlxTypedSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxTimer;

var comboGroup:FlxTypedSpriteGroup<FlxSprite>;

var combo:Int = 0;

var c_PIXELARTSCALE:Float = 6;
var epicMS:Float = 22.5;

var Ratings:Float = 1.14;
var Combo:Float = 1.06;

var timeForDisappear:Float = 0.68;

// Nuzzus
var Nuzzus:Bool = false;
var escaleNuzzusRatings:Float = 2.2;
var escaleNuzzusCombo:Float = 2;
var separationNuzzus:Float = 15;

var fadeTween:FlxTween;
var fadeTimer:FlxTimer;

function onCreate() {
    Nuzzus = (songName.toLowerCase() == 'sussus-nuzzus' || songName.toLowerCase() == 'sussus nuzzus');

    comboGroup = new FlxTypedSpriteGroup();
    comboGroup.scrollFactor.set(0, 0);
    game.add(comboGroup);

    fadeTimer = new FlxTimer();
}

function onCreatePost() {
    comboGroup.cameras = [game.camOther];
    
    // jeje like
    game.showRating = false;
    game.showComboNum = false;
    
    return Function_Continue;
}

function onUpdate(elapsed) {
    if (game.comboGroup != null) {
        game.comboGroup.forEach(function(spr:FlxSprite) {
            spr.alpha = 0;
            spr.visible = false;
        });
    }
}

function goodNoteHit(note) {
    if (note.isSustainNote) return;

    if (fadeTween != null) fadeTween.cancel();
    if (fadeTimer.active) fadeTimer.cancel();
    
    FlxTween.cancelTweensOf(comboGroup);
    comboGroup.alpha = 1;

    wipeRatings();
    
    combo = game.combo;
    
    var noteDiff:Float = Math.abs(note.strumTime - Conductor.songPosition + ClientPrefs.data.ratingOffset);
    var rating:String = (noteDiff <= epicMS) ? 'epic' : note.rating;
    
    popUpScore(rating);
    
    fadeTimer.start(timeForDisappear, function(tmr:FlxTimer) {
        fadeTween = FlxTween.tween(comboGroup, {alpha: 0}, 0.2, {ease: FlxEase.linear});
    });
}

function popUpScore(rating:String) {
    if (ClientPrefs.data.hideHud) return;
    
    displayRating(rating);
    if (combo >= 0) displayCombo(combo);
}

function wipeRatings() {
    while (comboGroup.length > 0) {
        var spr = comboGroup.members[0];
        FlxTween.cancelTweensOf(spr);
        FlxTween.cancelTweensOf(spr.scale);
        spr.destroy();
        comboGroup.remove(spr, true);
    }
}

function aplicarRebote(spr:FlxSprite, esRating:Bool) {
    var fuerza:Float = esRating ? Ratings : Combo;
    var baseScale:Float = 0;

    if (Nuzzus) {
        baseScale = esRating ? escaleNuzzusRatings : escaleNuzzusCombo;
    } else if (PlayState.isPixelStage) {
        baseScale = esRating ? (c_PIXELARTSCALE * 0.50) : (c_PIXELARTSCALE * 0.50);
    } else {
        baseScale = esRating ? 0.44 : 0.34;
    }

    spr.scale.set(baseScale * fuerza, baseScale * fuerza);
    FlxTween.tween(spr.scale, {x: baseScale, y: baseScale}, 0.3, {ease: FlxEase.circOut});
}

function displayRating(rating:String) {
    var path:String = rating;
    var isPixel:Bool = PlayState.isPixelStage;

    if (Nuzzus) {
        path = 'nuzzusUI/' + rating + '-nuzzus';
    } else if (isPixel) {
        path = 'pixelUI/' + rating + '-pixel';
    }

    var ratingSpr:FlxSprite = new FlxSprite().loadGraphic(Paths.image(path));
    
    var xPos:Float = ClientPrefs.data.middleScroll ? FlxG.width * 0.84 : FlxG.width * 0.498;
    var yPos:Float = FlxG.camera.height * 0.45 - 235;
    if (ClientPrefs.data.downScroll) yPos += 550;
    
    ratingSpr.setPosition(xPos, yPos);

    if (Nuzzus) {
        ratingSpr.setGraphicSize(Std.int(ratingSpr.width * escaleNuzzusRatings));
        ratingSpr.antialiasing = false;
    } else if (isPixel) {
        ratingSpr.setGraphicSize(Std.int(ratingSpr.width * c_PIXELARTSCALE * 0.48));
        ratingSpr.antialiasing = false;
    } else {
        ratingSpr.setGraphicSize(Std.int(ratingSpr.width * 0.44));
        ratingSpr.antialiasing = ClientPrefs.data.antialiasing;
    }

    ratingSpr.updateHitbox();
    ratingSpr.x -= ratingSpr.width * 0.5;
    ratingSpr.y -= ratingSpr.height * 0.5;

    comboGroup.add(ratingSpr);
    aplicarRebote(ratingSpr, true);
}

function displayCombo(combo:Int) {
    var isPixel:Bool = PlayState.isPixelStage;
    var prefix:String = Nuzzus ? 'nuzzusUI/' : (isPixel ? 'pixelUI/' : '');
    var suffix:String = Nuzzus ? '-nuzzus' : (isPixel ? '-pixel' : '');

    var xPos:Float = ClientPrefs.data.middleScroll ? FlxG.width * 0.916 : FlxG.width * 0.574;
    var yPos:Float = ClientPrefs.data.downScroll ? 569 : FlxG.camera.height * 0.17;

    var separatedScore:Array<Int> = [];
    var temp = combo;
    while (temp >= 1) {
        separatedScore.push(temp % 10);
        temp = Std.int(temp / 10);
    }
    while (separatedScore.length < 3) separatedScore.push(0);

    for (i in 0...separatedScore.length) {
        var num = separatedScore[i];
        var offset:Float = Nuzzus ? separationNuzzus : (isPixel ? 27 : 30);
        
        var numScore:FlxSprite = new FlxSprite(
            xPos - (offset * (i + 1)) - 65, 
            yPos
        ).loadGraphic(Paths.image(prefix + 'num' + num + suffix));

        if (Nuzzus) {
            numScore.setGraphicSize(Std.int(numScore.width * escaleNuzzusCombo));
            numScore.antialiasing = false;
        } else if (isPixel) {
            numScore.setGraphicSize(Std.int(numScore.width * c_PIXELARTSCALE * 0.5));
            numScore.antialiasing = false;
        } else {
            numScore.setGraphicSize(Std.int(numScore.width * 0.34));
            numScore.antialiasing = ClientPrefs.data.antialiasing;
        }

        numScore.updateHitbox();
        comboGroup.add(numScore);
        aplicarRebote(numScore, false);
    }
}