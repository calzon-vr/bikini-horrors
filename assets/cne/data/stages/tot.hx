import openfl.display.BlendMode;

var canShake:Bool = false;
var shakeTimer:Float = 0;
var shakeDuration:Float = 3;

var screenVignette:FlxSprite;
var blackOverlay;

public var timePassedTxt:FunkinText;
public var totalTimeTxt:FunkinText;

public var rankTxt:FunkinText;

var dadBaseY:Float = 0;
var dadBaseX:Float = 0;
var dadSineTime:Float = 2;
var dadSineAmount:Float = 60;
var dadSineSpeed:Float = 4;
var bobFly:Bool = false;

function create() {

    bgCam.zoom = 0.35;
    camGame.bgColor = 0x000000FF;
}

function startShake(duracion:Float) {
    canShake = true;
    shakeTimer = duracion;
}

function onSongStart() {
    FlxTween.tween(blackOverlay, {alpha: 0}, 5, {
        onComplete: function(twn:FlxTween) {
            remove(blackOverlay);
            blackOverlay.destroy();
        }
    });
}

function postCreate() {
    camZooming = true;
    
    scoreTxt.fieldWidth = 1000;
    accuracyTxt.fieldWidth = 1000;
    missesTxt.fieldWidth = 1000;

    scoreTxt.alignment = "left";
    accuracyTxt.alignment = "left";
    missesTxt.alignment = "left";

    scoreTxt.y = 630;
    accuracyTxt.y = 660;
    missesTxt.y = 600;

    var customFont = Paths.font("Unutterable-Regular.otf");

    scoreTxt.setFormat(customFont, 75, 0xFFFFFF);
    accuracyTxt.setFormat(customFont, 75, 0xFFFFFF);
    missesTxt.setFormat(customFont, 75, 0xFFFFFF);

    for (txt in [timePassedTxt, totalTimeTxt]) {
        if (txt != null) {
            txt.setFormat(customFont, txt == totalTimeTxt ? 90 : 75, 0xFFFFFF, txt == timePassedTxt);
            add(txt);
        }
    }

    add(scoreTxt);
    add(accuracyTxt);
    add(missesTxt);

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    dadBaseY = dad.y;
    dadBaseX = dad.x;


    yo.blend = BlendMode.ADD;
    soy.blend = BlendMode.ADD;
    el.blend = BlendMode.ADD;
    elegido.blend = BlendMode.ADD;

    spongesoul.blend = BlendMode.ADD;
    IDLE.blend = BlendMode.ADD;

    FlxTween.tween(
            IDLE,
            { y: IDLE.y - 30 }, 
            1.1,                  
            {
                ease: FlxEase.sineInOut,
                type: FlxTween.PINGPONG
            }
        );

    
}

function clockFloat()
    FlxTween.tween(
            clockshine,
            { y: clockshine.y - 90 }, 
            3,                  
            {
                ease: FlxEase.sineInOut,
                type: FlxTween.PINGPONG
            }
        );

function update(elapsed:Float) {
    if (scoreTxt != null) {
        scoreTxt.x = 80;
        scoreTxt.setFormat(Paths.font("Unutterable-Regular.otf"), 75, 0xFFFFFF);
    }

    if (accuracyTxt != null) {
        accuracyTxt.x = 80;
        accuracyTxt.setFormat(Paths.font("Unutterable-Regular.otf"), 75, 0xFFFFFF);
    }

    if (missesTxt != null) {
        missesTxt.x = 80;
        missesTxt.setFormat(Paths.font("Unutterable-Regular.otf"), 75, 0xFFFFFF);
    }

    //trace(dad.x);
    //trace(camGame.scroll.x);

    if (canShake) {
        FlxG.camera.shake(0.03, 0.03);

        shakeTimer -= elapsed;

        if (shakeTimer <= 0) {
            canShake = false;
        }
    }

    if (bobFly) {
        dadSineTime += elapsed * dadSineSpeed;
        dad.y = dadBaseY + Math.sin(dadSineTime) * dadSineAmount;
        dad.x = dadBaseX + Math.cos(dadSineTime / 2) * 1.5 * dadSineAmount;
        dad.angle = Math.cos(dadSineTime / 2) * dadSineAmount / 50;
    }
}

function stepHit(step:Int) {

    

    if (curStep == 576) {
        FlxTween.tween(act1, {alpha: 0.8}, 0.3);
    }

    if (curStep == 640) {
        FlxTween.tween(act1, {alpha: 0}, 1);
    }

    if (curStep == 448) {
        isTimerLocked = true;
    }

    if ([1456, 2736, 4544].contains(curStep)) {
        FlxTween.tween(fondo, {alpha: 0.3}, 1.7);
        FlxTween.tween(camera, {zoom: camera.zoom + 0.6}, 1.7, {ease: FlxEase.quintIn});
    }

    if ([1472, 2752].contains(curStep)) {
        fondo.alpha = 0;
        fondo_blue.alpha = 1;
        startShake(0.2);
    }

    if ([1728, 3264].contains(curStep)) {
        fondo.alpha = 1;
        fondo_blue.alpha = 0;
    }

    if (curStep == 1720) {
        FlxTween.tween(camGame.scroll, {y: camGame.scroll.y - 1600}, 0.8, {ease: FlxEase.quintIn});
    }

    if (curStep == 1728) {
        FlxTween.tween(act2, {alpha: 0.8}, 0.3);
        gf.x = 220;
        gf.y = 212;
        camGame.scroll.x = 728;
    }

    if (curStep == 1792) {
        FlxTween.tween(act2, {alpha: 0}, 1);
    }

    if (curStep == 2112) {
        FlxTween.tween(luz, {alpha: 1}, 0.5);
        FlxTween.tween(fondo, {alpha: 0.5}, 0.5);
    }

    if (curStep == 3256) {
        FlxTween.tween(camGame.scroll, {x: camGame.scroll.x + 820}, 0.8, {ease: FlxEase.quintIn});
    }

    if (curStep == 2352) {
        FlxTween.tween(luz, {alpha: 0}, 1);
        FlxTween.tween(fondo, {alpha: 1}, 1);
    }

    if ([3008, 3072, 3136, 3200].contains(curStep)) {
        reloj.alpha = 1;
    }

    if ([3009, 3073, 3137, 3201].contains(curStep)) {
        FlxTween.tween(reloj, {alpha: 0}, 0.2);
    }

    if (curStep == 3328) {
        muelto.alpha= 1;
        dad.x = dad.x + 1500;
    }

    if (curStep == 3264) {
        gf.x = 750;
        gf.y = 512;
    }

    if (curStep == 3392) {
        FlxTween.tween(camGame.scroll, {x: 1602}, 1.6, {ease: FlxEase.quartInOut});
        FlxTween.tween(camGame.scroll, {y: 571}, 1.6, {ease: FlxEase.quartInOut});
    }

    if (curStep == 3398) {
        FlxTween.tween(dad, {x: dad.x - 1500}, 0.7, {onComplete: dad.playAnim("idle")});
    }

    if (curStep == 3408) {
        FlxTween.tween(act3, {alpha: 0.8}, 0.3);
    }

    if (curStep == 3472) {
        FlxTween.tween(act3, {alpha: 0}, 1);
    }

    if (curStep == 3920) {
        FlxTween.tween(CORRE, {x: CORRE.x - 1500}, 23);
    }

    //PLANKTON MECHANIC
    if ([3552, 3584, 3688, 3752, 3816, 3880, 4208, 4272, 4336, 4416].contains(curStep)) {
        FlxTween.tween(dad, {x: dad.x - 7000}, 0.5, {onComplete: function(tween:FlxTween) {dad.x = -226;}});
    }

    if (curStep == 4560) {
        muelto.alpha= 0;
        fondo.alpha = 0;
        remove(muelto);
        muelto.destroy();
        remove(fondo);
        fondo.destroy();
        remove(fondo_blue);
        fondo_blue.destroy();
        fondo_final.alpha = 1;
        clockshine.alpha = 1;
        colina_2.alpha = 1;
        colina_1.alpha = 1;
        cielo.alpha = 1;
        startShake(0.2);

        bobFly = true;

        gf.x = -910;
        gf.y = 212;
    }

    if (curStep == 4808) {
        FlxTween.tween(camera, {zoom: camera.zoom + 0.8}, 0.8, {ease: FlxEase.quintIn});
    }

    if ([5376].contains(curStep)) {
        FlxTween.tween(cielo, {alpha: 0.3}, 1.7);
        FlxTween.tween(camera, {zoom: camera.zoom + 0.8}, 1.7, {ease: FlxEase.quintIn});
    }

    ///ELEGIDO

    if (curStep == 4780) {
        yo.alpha= 0.5;
    }

    if (curStep == 4784) {
        soy.alpha= 0.5;
    }

    if (curStep == 4795) {
        el.alpha= 0.5;
        spongesoul.alpha = 1;
    }

    if (curStep == 4796) {
        spongesoul.playAnim("idle");
    }

    if (curStep == 4798) {
        elegido.alpha= 0.5;
    }


    if (curStep == 4816) {
        yo.alpha= 0;
        soy.alpha= 0;
        el.alpha= 0;
        elegido.alpha= 0;
        IDLE.alpha = 1;
        spongesoul.alpha = 0;
        boyfriend.cameraOffset.y = boyfriend.cameraOffset.y -150;

        FlxTween.tween(clockshine, {y: clockshine.y - 1700}, 3, {ease: FlxEase.quadInOut});
    }

    if (curStep == 4864) {
        clockFloat(true);
    }
}