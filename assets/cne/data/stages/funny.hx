import funkin.backend.system.Flags;

var originalYwario: Float;
var originalYwaluigi: Float;
var stepCount: Int = 0;
var stepCountParty: Int = 0;
var nextDirection: Bool = false;
var originalYbigbob: Float;
var falso;
var titan;
var originalYtitan: Float;
var originalXfalso: Float;
var camStrumChat:FlxCamera;
var camStrumFalso:FlxCamera;
var camStrumTitan:FlxCamera;

var baseSpot1X:Float = 0;
var baseSpot1Y:Float = 0;
var baseSpot1Scale:Float = 1;
var baseSpot2X:Float = 0;
var baseSpot2Y:Float = 0;
var baseSpot2Scale:Float = 1;

var wobbleAmount:Float = 25;
var scaleAmount:Float = 0.1;
var wobbleSpeed:Float = 1.66;
var wobbleTime:Float = 0;
var spot1WobbleX:Float = 0;
var spot1WobbleY:Float = 0;
var spot1WobbleScale:Float = 1;
var spot2WobbleX:Float = 0;
var spot2WobbleY:Float = 0;
var spot2WobbleScale:Float = 1;

var bobselferPool:Array<String> = [];
var bobselferIndex:Int = 0;
var bobselferCacheNames:Array<String> = [];
var bobselferCacheFrames:Array<Dynamic> = [];

var partyTint:CustomShader;
var partyColors:Array<Array<Float>> = [
    [0.55, 0.02, 0.02],
    [0.60, 0.12, 0.01],
    [0.55, 0.45, 0.01],
    [0.02, 0.38, 0.04],
    [0.02, 0.12, 0.55],
    [0.22, 0.02, 0.48],
    [0.55, 0.02, 0.22]
];

var lastPartyColor:Int = -1;

function postCreate() {

    falso = strumLines.members[2].characters[0];
    titan = strumLines.members[3].characters[0];
    falso.scale.x -= 0.05;
    falso.scale.y -= 0.05;
    falso.y -= 50;
    titan.scale.x += 0.05;
    titan.scale.y += 0.05;
    titan.y -= 100;
    originalYwario = wawario.y;
    originalYwaluigi = wawaluigi.y;
    originalYbigbob = bigbob.y;
    originalXfalso = falso.x;
    originalYtitan = titan.y;
    wawario.y -= 2000;
    wawario.playAnim("idle");
    wawaluigi.y -= 2000;
    wawaluigi.playAnim("idle");
    bigbob.y -= 2000;
    falso.x -= 2000;
    titan.y -= 2000;

    dad.alpha = 0;
    bf.alpha = 0;
    truck.x -= 2000;
    truck.alpha = 0;
    heaven.alpha = 0;
    bg.alpha = 0;
    floor.alpha = 0;
    sign.alpha = 0;
    camHUD.alpha = 0;
    lightsout.alpha = 0;
    spot1.x -= 1500;
    spot2.x += 1500;
    spot1.y -= 750;
    spot2.y += 750;
    baseSpot1X = spot1.x;
    baseSpot1Y = spot1.y;
    baseSpot1Scale = spot1.scale.x;
    baseSpot2X = spot2.x;
    baseSpot2Y = spot2.y;
    baseSpot2Scale = spot2.scale.x;
    mic.alpha = 0;

    partyTint = new CustomShader("partyTint");
    partyTint.tintColor = [0.0, 0.0, 0.0];
    lightsout.shader = partyTint;

    camStrumChat = new HudCamera();
    camStrumChat.bgColor = 0;
    FlxG.cameras.add(camStrumChat, false);
    strumLines.members[0].cameras = [camStrumChat];
    camStrumChat.alpha = 0;

    camStrumFalso = new HudCamera();
    camStrumFalso.bgColor = 0;
    FlxG.cameras.add(camStrumFalso, false);
    strumLines.members[2].cameras = [camStrumFalso];
    camStrumFalso.alpha = 0;
    camStrumFalso.x -= 200;

    camStrumTitan = new HudCamera();
    camStrumTitan.bgColor = 0;
    FlxG.cameras.add(camStrumTitan, false);
    strumLines.members[3].cameras = [camStrumTitan];
    camStrumTitan.alpha = 0;
    camStrumTitan.x -= 200;

    camStrumChat.downscroll = PlayState.instance.downscroll;
    camStrumFalso.downscroll = PlayState.instance.downscroll;
    camStrumTitan.downscroll = PlayState.instance.downscroll;

    initBobselfers();
}

function update(elapsed:Float) {
    wobbleTime += elapsed;

    spot1WobbleX = Math.sin(wobbleTime * wobbleSpeed) * wobbleAmount;
    spot1WobbleY = Math.cos(wobbleTime * wobbleSpeed * 0.8) * wobbleAmount;
    spot1WobbleScale = Math.sin(wobbleTime * wobbleSpeed * 1.2) * scaleAmount;

    spot2WobbleX = Math.sin(wobbleTime * wobbleSpeed + 2) * wobbleAmount;
    spot2WobbleY = Math.cos(wobbleTime * wobbleSpeed * 0.8 + 2) * wobbleAmount;
    spot2WobbleScale = Math.sin(wobbleTime * wobbleSpeed * 1.2 + 2) * scaleAmount;

    spot1.x += spot1WobbleX * elapsed;
    spot1.y += spot1WobbleY * elapsed;

    spot2.x += spot2WobbleX * elapsed;
    spot2.y += spot2WobbleY * elapsed;
}

function waAnimation() {
    bobselfer(nextDirection);
    nextDirection = !nextDirection;
    stepCount = 0;
}

function stepHit(curStep:Int) {
    if (curStep >= 272 && curStep < 2160) {
        stepCount += 1;
        if (stepCount >= 24) {
            waAnimation();
        }

    }
    if (curStep >= 1872 && curStep <= 2112) {
        stepCountParty += 1;
        if (stepCountParty >= 4) {
            randomPartyColor();
            stepCountParty = 0;
        }
    }
    if (curStep >= 2112 && curStep < 2160) {
        stepCountParty += 1;
        if (stepCountParty >= 8) {
            randomPartyColor();
            stepCountParty = 0;
        }
    }

    switch (curStep) {
        case 4:
            FlxTween.tween(truck, {x : 634, alpha : 1}, 0.5, {ease: FlxEase.expoOut});
            FlxTween.tween(dad, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(bf, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(heaven, {alpha : 1}, .95, {ease: FlxEase.expoOut});
            FlxTween.tween(bg, {alpha : 1}, .9, {ease: FlxEase.expoOut});
            FlxTween.tween(floor, {alpha : 1}, .85, {ease: FlxEase.expoOut});
            FlxTween.tween(sign, {alpha : 1}, .8, {ease: FlxEase.expoOut});
        case 8:
            FlxTween.tween(truck, {x : 614, angle : .5}, 0.33, {ease: FlxEase.expoOut});
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumChat, {alpha : 1}, 1, {ease: FlxEase.expoOut});
        case 252:
            FlxTween.tween(wawario, {y : originalYwario}, 0.15, {ease: FlxEase.expoOut});
            FlxTween.tween(wawaluigi, {y : originalYwaluigi}, 0.15, {ease: FlxEase.expoOut});
        case 253:
            camGame.shake(0.008, 0.35); 
            FlxTween.tween(truck, {"scale.x": 0.9, "scale.y": 0, y: truck.y + truck.height / 4}, .4, { ease: FlxEase.backOut});
        case 256:
            wawario.playAnim("laugh", true);
            wawaluigi.playAnim("laugh", true);
        case 272:
            wawario.playAnim("idle", true);
            wawaluigi.playAnim("idle", true);
        case 672:
            FlxTween.tween(falso, {x : originalXfalso}, 2.1, {onComplete:function(_){
                    falso.playAnim("catch");
                }});
            falso.playAnim("walk");
            bf.playAnim("singDOWN");
            FlxTween.tween(bf, {x : bf.x + 300}, .4, {ease: FlxEase.expoOut});
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumChat, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            camStrumFalso.visible = false;
            
        case 676:
            bf.playAnim("spin");
            FlxTween.tween(bf, {x : bf.x - 1250}, .8, {ease: FlxEase.quadOut});
        case 680:
            FlxTween.tween(camStrumChat, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumFalso, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
        case 684:
            dad.playAnim("dead");
            FlxTween.tween(dad, {x : -1500, y : -500}, 3, {ease: FlxEase.expoOut});
            mic.alpha = 1;
            FlxTween.tween(mic, {y : mic.y - 400}, .7, {ease: FlxEase.expoOut, onComplete:function(_){
                FlxTween.tween(mic, {y : mic.y + 400}, .5, {ease: FlxEase.expoIn, onComplete:function(_){
                    mic.alpha = 0;
                }});
            }});
            FlxTween.tween(mic, {angle : 1280}, 4);
            FlxTween.tween(bf, {x : 1864.66}, 1, {ease: FlxEase.quadOut, onComplete:function(_){
                bf.playAnim("idle");
            }});
        case 714:
            light();
            camStrumFalso.alpha = 0;
            camStrumFalso.visible = true;
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumFalso, {alpha : 1}, 1, {ease: FlxEase.expoOut});
        case 720:
            FlxTween.tween(spot1, {x : baseSpot1X + 1500, y : baseSpot1Y + 750}, 2, {ease: FlxEase.expoOut});
            FlxTween.tween(spot2, {x : baseSpot2X - 1500, y : baseSpot2Y - 750}, 2, {ease: FlxEase.expoOut});
        case 888:
            FlxTween.tween(spot1, {"scale.x": 1.1, "scale.y": 1.1}, 2, {ease: FlxEase.expoOut});
            FlxTween.tween(spot2, {"scale.x": 1.1, "scale.y": 1.1}, 2, {ease: FlxEase.expoOut});
        case 912:
            FlxTween.tween(spot1, {alpha : 0, "scale.x": 3, "scale.y": 3}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(spot2, {alpha : 0, "scale.x": 3, "scale.y": 3}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(lightsout, {alpha : 0}, 1, {ease: FlxEase.expoOut});
        case 1441:
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumFalso, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            camStrumTitan.visible = false;
            bf.playAnim("singDOWN");
            FlxTween.tween(bf, {x : bf.x + 300}, .4, {ease: FlxEase.expoOut});
        case 1445:
            bf.playAnim("spin");
            FlxTween.tween(bf, {x : bf.x - 1250}, .8, {ease: FlxEase.quadOut});
        case 1446:
            FlxTween.tween(camStrumFalso, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumTitan, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
        case 1453:
            falso.playAnim("dead");
            FlxTween.tween(falso, {x : -1500, y : -500}, 3, {ease: FlxEase.expoOut});
            FlxTween.tween(bf, {x : 1864.66}, 1, {ease: FlxEase.quadOut,onComplete:function(_){
                bf.playAnim("idle");
            }});
        case 1472:
        titan.angle = 2000;
            FlxTween.tween(titan, {y : originalYtitan, angle: 0}, .4, {ease: FlxEase.expoOut});
            titan.playAnim("singDOWN");
        case 1478:
            camStrumTitan.alpha = 0;
            camStrumTitan.visible = true;
            titan.playAnim("idle");
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumTitan, {alpha : 1}, 1, {ease: FlxEase.expoOut});
        case 1872:
            randomPartyColor();
            FlxTween.tween(lightsout, {alpha : .35}, .25, {ease: FlxEase.expoOut});
        case 2160:
            partyTint.tintColor = [0.0, 0.0, 0.0];
            FlxTween.tween(lightsout, {alpha : 0}, .5, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumTitan, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.expoOut});
        case 2168:
            FlxTween.tween(bigbob, {y : originalYbigbob}, .6, {ease: FlxEase.expoIn});
        case 2174:
            camGame.shake(0.08, 0.8); 
    }
}

function light() {
    lightsout.alpha = 1;

    new FlxTimer().start(0.1, function(tmr) {
        lightsout.alpha = 0;

        new FlxTimer().start(0.07, function(tmr) {
            lightsout.alpha = 1;

            new FlxTimer().start(0.18, function(tmr) {
                lightsout.alpha = 0;

                new FlxTimer().start(0.25, function(tmr) {
                    lightsout.alpha = 1;
                });
            });
        });
    });
}

function randomPartyColor() {
    var index:Int;

    do {
        index = FlxG.random.int(0, partyColors.length - 1);
    } while (index == lastPartyColor);

    lastPartyColor = index;
    partyTint.tintColor = partyColors[index];
}

function bobselfer(dir:Bool) {
    if (bobselferPool.length == 0) {
        trace("theres no bobselfers why would you do that");
        return;
    }

    if (bobselferIndex >= bobselferPool.length) {
        shuffleBobselferPool();
        bobselferIndex = 0;
    }

    var name = bobselferPool[bobselferIndex];
    bobselferIndex++;

    var distance:Float = 2500;
    var duration:Float = 2.0;

    var char = new FlxSprite();

    var cachedFrames = getBobselferFrames(name);

    if (cachedFrames != null) {
        char.frames = cachedFrames;
    } else {
        char.frames = Paths.getSparrowAtlas("bobselfers/" + name);
        cacheBobselferFrames(name, char.frames);
    }

    char.animation.addByPrefix("run", "run", 30, true);
    char.animation.addByPrefix("dead", "dead", 24, false);

    if (dir) {
        char.x = FlxG.width + 2850;
        char.flipX = true;
    } else {
        char.x = -1600;
        char.flipX = false;
    }

    char.scale.set(0.45, 0.45);
    var floorY:Float = 1350;

    char.updateHitbox();
    alignBobselferToFloor(char, floorY);

    var sign = PlayState.instance.stage.getSprite("sign");
    var signIndex = PlayState.instance.members.indexOf(sign);

    if (sign != null && signIndex != -1) {
        PlayState.instance.insert(signIndex, char);
    } else {
        add(char);
    }
    char.animation.play("run");
    
    var deadOffsetY: Float = -100;
    var deadOffsetX: Float = 0;

    // SPECIAL BOBSELFERS BECAUSE MY SYSTEM IS SHIT
    switch (name) {
        case "elkbob":
            char.y -= 100;
        case "DILLLONBOB":
            char.y -= 100;
        case "sans_bob":
            char.y -= 120;
            deadOffsetX = 20;
            deadOffsetY = -30;
        case "JakeJuniorBob":
            char.y -= 80;

    }

    var targetX:Float = dir
        ? char.x - distance
        : char.x + distance;

    FlxTween.tween(char, {x: targetX}, duration, {
        ease: FlxEase.linear,
        onComplete: function(tween) {
            char.animation.play("dead", true);
            char.y += deadOffsetY;

            if (dir) {
                char.x += deadOffsetX;
                wawaluigi.playAnim("attack");

                new FlxTimer().start(0.33, function(_) {
                    wawaluigi.playAnim("idle");
                });
            } else {
                char.x -= deadOffsetX;
                wawario.playAnim("attack");

                new FlxTimer().start(0.33, function(_) {
                    wawario.playAnim("idle");
                });
            }


            char.animation.finishCallback = function(animName:String) {
                if (animName == "dead") {
                    char.animation.finishCallback = null;

                    new FlxTimer().start(1, function(timer) {
                        remove(char);
                        char.destroy();
                    });
                }
            };
        }
    });
}

function initBobselfers() {
    bobselferPool = [];
    bobselferIndex = 0;

    bobselferCacheNames = [];
    bobselferCacheFrames = [];

    var files:Array<String> =
        Paths.getFolderContent("images/bobselfers");


    for (file in files) {
        if (StringTools.endsWith(file.toLowerCase(), ".png")) {
            var name = file.substr(0, file.length - 4);

            if (files.indexOf(name + ".xml") != -1) {
                bobselferPool.push(name);
            }
        }
    }


    for (name in bobselferPool) {
        try {
            var frames = Paths.getSparrowAtlas("bobselfers/" + name);

            cacheBobselferFrames(name, frames);
        } catch (e:Dynamic) {
            trace("error with bobselfer " + name + ": " + e);
        }
    }

    // shuffleBobselferPool();
}

function shuffleBobselferPool() {
    for (i in 0...bobselferPool.length) {
        var j = FlxG.random.int(i, bobselferPool.length - 1);

        var temp = bobselferPool[i];
        bobselferPool[i] = bobselferPool[j];
        bobselferPool[j] = temp;
    }
}

function getBobselferFrames(name:String):Dynamic {
    var index = bobselferCacheNames.indexOf(name);

    if (index != -1) {
        return bobselferCacheFrames[index];
    }

    return null;
}

function cacheBobselferFrames(name:String, frames:Dynamic) {
    var index = bobselferCacheNames.indexOf(name);

    if (index != -1) {
        bobselferCacheFrames[index] = frames;
    } else {
        bobselferCacheNames.push(name);
        bobselferCacheFrames.push(frames);
    }
}

function alignBobselferToFloor(char:FlxSprite, floorY:Float) {
    if (char.frame == null) return;

    var frame = char.frame;

    var visibleBottom:Float =
        frame.offset.y + frame.frame.height;

    char.y = floorY - visibleBottom * char.scale.y;
}
