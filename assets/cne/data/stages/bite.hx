

import flixel.ui.FlxBar;
import flixel.ui.FlxBar.FlxBarFillDirection;
import flixel.util.FlxGradient;
import flixel.util.FlxStringUtil;

var youtubeBar:FlxBar;
var youtubeTrack:FlxBar;
var youtubeGradient:FlxSprite;
var youtubePause:FlxSprite;
var youtubeSkip:FlxSprite;
var youtubeVolume:FlxSprite;
var youtubeTime:FlxText;
var josejuanlike:FlxSprite;
var member0OriginalX:Float;
var boyfriendOriginalX:Float;
var leftDoorDown:Bool = false;
var rightDoorDown:Bool = false;
var leftDoorMoving:Bool = false;
var rightDoorMoving:Bool = false;

function postCreate() {
    member0OriginalX = strumLines.members[0].characters[0].x;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    josejuanlike = new FlxSprite();
    josejuanlike.frames = Paths.getSparrowAtlas('josejuanlike');
    josejuanlike.animation.addByPrefix('josejuan', 'josejuan', 24, false);
    josejuanlike.cameras = [camHUD];
    josejuanlike.scrollFactor.set(0, 0);
    josejuanlike.scale.set(0.8, 0.8);
    josejuanlike.alpha = 0;
    josejuanlike.screenCenter(FlxAxes.X);
    josejuanlike.y = camHUD.downscroll ? -580 : 180;
    add(josejuanlike);

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;
    scoreTxt.alpha = 0;
    accuracyTxt.alpha = 0;
    missesTxt.alpha = 0;
    missesTxt.alpha = 0;

    bar = new FlxCamera(0, 0, FlxG.width, FlxG.height);
    bar.bgColor = 0x00000000;
    FlxG.cameras.add(bar, false);

    youtubeGradient = FlxGradient.createGradientFlxSprite(FlxG.width, 100, [0x00000000, 0xA4000000], 1, 90);
    youtubeGradient.setPosition(0, 620);
    youtubeGradient.cameras = [bar];
    add(youtubeGradient);

    youtubeTrack = new FlxBar(0, 675, FlxBarFillDirection.LEFT_TO_RIGHT, 1226, 3);
    youtubeTrack.createFilledBar(0x50FFFFFF, 0x50FFFFFF);
    youtubeTrack.numDivisions = 1000;
    youtubeTrack.cameras = [bar];
    youtubeTrack.screenCenter(FlxAxes.X);
    add(youtubeTrack);

    youtubeBar = new FlxBar(0, 675, FlxBarFillDirection.LEFT_TO_RIGHT, 1226, 3);
    youtubeBar.createFilledBar(0x00000000, 0xFFFF0000);
    youtubeBar.numDivisions = 1000;
    youtubeBar.cameras = [bar];
    youtubeBar.screenCenter(FlxAxes.X);
    youtubeBar.percent = 0;
    add(youtubeBar);

    youtubePause = new FlxSprite(0, 650).loadGraphic(Paths.image('china/pause'));
    youtubePause.scale.set(0.65, 0.65);
    youtubePause.cameras = [bar];
    add(youtubePause);

    youtubeSkip = new FlxSprite(youtubePause.x + 60, 650).loadGraphic(Paths.image('china/skip'));
    youtubeSkip.scale.set(0.65, 0.65);
    youtubeSkip.cameras = [bar];
    add(youtubeSkip);

    youtubeVolume = new FlxSprite(youtubeSkip.x + 60, 650).loadGraphic(Paths.image('china/volume'));
    youtubeVolume.scale.set(0.65, 0.65);
    youtubeVolume.cameras = [bar];
    add(youtubeVolume);

    youtubeTime = new FunkinText(210, 687, 0, "", 20, false);
    youtubeTime.text = '0:00 / ' + FlxStringUtil.formatTime(inst.length / 1000);
    youtubeTime.font = Paths.font('Roboto-Regular.ttf');
    youtubeTime.cameras = [bar];
    add(youtubeTime);

    strumLines.members[0].characters[0].alpha = 0;
    strumLines.members[2].characters[0].alpha = 0;
    strumLines.members[3].characters[0].alpha = 0;
    strumLines.members[4].characters[0].alpha = 0;
    strumLines.members[5].characters[0].alpha = 0;
    strumLines.members[6].characters[0].alpha = 0;

    bite_door_l.visible = false;
    bite_door_r.visible = false;


}

function postUpdate(elapsed:Float) {
    if (youtubeBar == null || inst == null || inst.length <= 0) return;

    var songPosition:Float = FlxMath.bound(Conductor.songPosition, 0, inst.length);
    youtubeBar.percent = songPosition / inst.length * 100;
    youtubeTime.text = FlxStringUtil.formatTime(songPosition / 1000) + ' / ' + FlxStringUtil.formatTime(inst.length / 1000);
}

function opencloseDoor(side:String) {
    var duration:Float = (Conductor.stepCrochet / 1000) * 4;

    switch (side.toLowerCase()) {
        case "left":
            if (leftDoorMoving) return;

            leftDoorMoving = true;
            bite_door_l.visible = true;
            var leftTargetY:Float = bite_door_l.y + (leftDoorDown ? -1500 : 1500);

            FlxTween.tween(bite_door_l, { y: leftTargetY }, duration, {
                ease: FlxEase.linear,
                onComplete: function(twn:FlxTween) {
                    leftDoorDown = !leftDoorDown;
                    leftDoorMoving = false;
                    if (!leftDoorDown) bite_door_l.visible = false;
                }
            });

        case "right":
            if (rightDoorMoving) return;

            rightDoorMoving = true;
            bite_door_r.visible = true;
            var rightTargetY:Float = bite_door_r.y + (rightDoorDown ? -1500 : 1500);

            FlxTween.tween(bite_door_r, { y: rightTargetY }, duration, {
                ease: FlxEase.linear,
                onComplete: function(twn:FlxTween) {
                    rightDoorDown = !rightDoorDown;
                    rightDoorMoving = false;
                    if (!rightDoorDown) bite_door_r.visible = false;
                }
            });

        default:
            trace('opencloseDoor: use "left" or "right".');
    }
}

function jumpscare(show:Bool) {
    if (show) {
        bobscare.alpha = 1;
        black.alpha = 1;
        bobscare.playAnim("Jumpscare", true);
    } else {
        bobscare.alpha = 0;
        black.alpha = 0;
        bobscare.animation.stop();
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            FlxTween.tween(blackOverlay, { alpha: 0 }, 0.5, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                }
            });
            
        case 30:
            josejuanlike.alpha = 1;
            josejuanlike.animation.play("josejuan", true);

        case 92:
            fnab_title.alpha = 1;
            FlxTween.tween(fnab_title, { alpha: 0 }, 3);

        case 160:
            help_wanted.alpha = 1;
            FlxTween.tween(help_wanted, { alpha: 0 }, 3);

        case 192:
            black.alpha = 1;
            FlxTween.tween(black, { alpha: 0 }, 3);

        case 1272:
            camera.alpha = 1;
            camera.animation.finishCallback = function(animName:String) {
                if (animName == "cameraFlip") {
                    camera.playAnim("cameraLoop", true);
                }
            };
            camera.playAnim("cameraFlip", true);

        case 1276:
            camara_bg.alpha = 1;

        case 248:
            strumLines.members[0].characters[0].alpha = 1;

        case 738:
            FlxTween.tween(
                strumLines.members[0].characters[0],
                { x: member0OriginalX + 600 },
                2,
                { ease: FlxEase.quadIn }
            );

        case 747:
            boyfriendOriginalX = boyfriend.x;
            FlxTween.tween(
                boyfriend,
                { x: boyfriendOriginalX + 1660 },
                2,
                { ease: FlxEase.quadInOut }
            );

        case 764:
            bite_bg_r.alpha = 1;
            opencloseDoor("right");

        case 770:
            bite_bg_r.alpha = 0;

        case 1216:
            var member2ExitX:Float = strumLines.members[2].characters[0].x - 1000;
            FlxTween.tween(
                strumLines.members[2].characters[0],
                { x: member2ExitX },
                2,
                { ease: FlxEase.quadIn }
            );

        case 1244:
            bite_bg_l.alpha = 1;
            opencloseDoor("left");

        case 2300:
            opencloseDoor("right");
            opencloseDoor("left");

        case 1250:
            bite_bg_l.alpha = 0;

        case 760:
            boyfriend.flipX = !boyfriend.flipX;

        case 768:
            strumLines.members[0].characters[0].alpha = 0;
            strumLines.members[2].characters[0].alpha = 1;

            strumLines.members[2].characters[0].x -= 500;

        case 769:
            var member2TargetX:Float = strumLines.members[2].characters[0].x + 500;
            FlxTween.tween(
                strumLines.members[2].characters[0],
                { x: member2TargetX },
                1,
                { ease: FlxEase.quadOut }
            );

        case 1280:
            strumLines.members[2].characters[0].alpha = 0;

        case 1786:
            strumLines.members[3].characters[0].alpha = 1;
            pissScare.alpha = 1;
            camara_bg.alpha = 0;
            camera.alpha = 0;

        case 1820, 1920:
            pissScare.alpha = 1;

        case 1792, 1824, 1936:
            pissScare.alpha = 0;

        case 2304:
            strumLines.members[3].characters[0].alpha = 1;
            FlxTween.tween(strumLines.members[3].characters[0], { alpha: 0 }, 1);

        case 2336:
            strumLines.members[4].characters[0].alpha = 1;
            var originalX:Float = strumLines.members[4].characters[0].x;
            strumLines.members[4].characters[0].x = originalX - 450;
            FlxTween.tween(strumLines.members[4].characters[0], { x: originalX }, 10);

        case 2492:
            garyScare.alpha = 1;

        case 2496:
            garyScare.alpha = 0;

        case 3136:
            FlxTween.tween(
                boyfriend,
                { x: boyfriendOriginalX },
                2,
                { ease: FlxEase.quadInOut }
            );

        case 3138:
            boyfriend.flipX = !boyfriend.flipX;
        
        case 3165:
            strumLines.members[4].characters[0].alpha = 0;
            strumLines.members[0].characters[0].x = member0OriginalX;
            strumLines.members[0].characters[0].alpha = 1;

        case 247, 312, 314, 316, 384, 400, 416, 432, 442, 443, 444, 640, 3164, 3230, 3231, 3232, 3234, 3236, 3238, 3240, 3242, 3244, 3246, 3752, 3754, 3756, 3824, 3840, 3856, 3872, 3882, 3883, 3884, 3944:
            jumpscare(true);

        case 256, 320, 386, 402, 418, 434, 448, 650, 3168, 3252, 3760, 3826, 3842, 3858, 3874, 3888:
            jumpscare(false);

        case 3952:
            end.alpha = 1;

    }
}
