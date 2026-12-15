var canDodge:Bool = false;
var dodgeTimer:Float = 0;
var dodgeDuration:Float = 0.45;


function postCreate()
{

    semaforo = new FlxSprite(600, 900);
    semaforo.frames = Paths.getSparrowAtlas('game/healthbar/semaforo/semaforo');
    semaforo.animation.addByPrefix('red', 'red', 24, true);
    semaforo.animation.addByPrefix('yellow', 'yellow', 24, true);
    semaforo.animation.addByPrefix('green', 'green', 24, true);
    semaforo.animation.addByPrefix('empty', 'empty', 24, true);
    semaforo.cameras = [camHUD];
    semaforo.scale.set(0.7, 0.7);
    semaforo.updateHitbox();
    semaforo.animation.play('empty');
    add(semaforo);

    press = new FlxSprite(725, 425);
    press.loadGraphic(Paths.image("game/healthbar/semaforo/PRESS"));
    press.cameras = [camHUD];
    press.scale.set(0.6, 0.6);
    press.updateHitbox(); 
    press.alpha = 0;
    add(press);

    if (camHUD.downscroll) {
        semaforo.flipY = true;
    }
}


function stepHit(step:Int) {

    if (FlxG.save.data.mech == false) {
        if (curStep == 3264) {
            FlxTween.tween(semaforo, {y: 500}, 1.5, {ease: FlxEase.quartOut});
        }

        if (curStep == 3272) {
            FlxTween.tween(press, {alpha: 1}, 0.7);
        }

        if (curStep == 3308) {
            FlxTween.tween(press, {alpha: 0}, 0.7);
        }

        if ([3536, 3568, 3672, 3736, 3800, 3864, 4192, 4256, 4320, 4400].contains(step)) {
            semaforo.animation.play('red');
            FlxG.sound.play(Paths.sound("semaforo"), 1.5);
        }

        if ([3544, 3576, 3680, 3744, 3808, 3872, 4200, 4264, 4328, 4408].contains(step)) {
            semaforo.animation.play('yellow');
            FlxG.sound.play(Paths.sound("semaforo"), 1.5);
        }

        if ([3551, 3583, 3687, 3751, 3815, 3879, 4207, 4271, 4335, 4415].contains(step)) {
            canDodge = true;
            dodgeTimer = dodgeDuration;
        }

        if ([3552, 3584, 3688, 3752, 3816, 3880, 4208, 4272, 4336, 4416].contains(step)) {
            FlxG.sound.play(Paths.sound("naiu"), 1);
            semaforo.animation.play('green');
            FlxG.sound.play(Paths.sound("semafoGO"), 1.3);
        }

        if ([3560, 3592, 3696, 3760, 3824, 3888, 4216, 4280, 4344, 4424].contains(step)) {
            semaforo.animation.play('empty');
        }

        if (curStep == 4544) {
            FlxTween.tween(semaforo, {y: 900}, 1.5, {ease: FlxEase.quartIn});
        }
    } else {
        if ([3551, 3583, 3687, 3751, 3815, 3879, 4207, 4271, 4335, 4415].contains(step)) {
            boyfriend.playAnim('dodge');
        }
    }
}

function update(elapsed:Float) {
    if (FlxG.save.data.mech == false) {
        if (canDodge) {

            if (FlxG.keys.justPressed.SPACE) {
                boyfriend.playAnim('dodge');

                canDodge = false;
                dodgeTimer = 0;
            }
            else {
                dodgeTimer -= elapsed;

                if (dodgeTimer <= 0) {
                    canDodge = false;
                    health -= 1.4;
                    FlxG.sound.play(Paths.sound("crash"), 1);
                }
            }
        }
    }
}