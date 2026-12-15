
import haxe.Json;
import openfl.utils.Assets;
import flixel.FlxG;
import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

var cleanupCover:FlxSprite;

var water:CustomShader = null;
var green:CustomShader = new CustomShader("NebulaGreenscreen");

var musicTitle:FlxText;
var musicNames:FlxText;
var artTitle:FlxText;
var artNames:FlxText;
var codeTitle:FlxText;
var codeNames:FlxText;
var chartTitle:FlxText;
var chartNames:FlxText;
var photographerTitle:FlxText;
var photographerNames:FlxText;

var bgSprite:FlxSprite;
var guater:FlxSprite;
var portrait:FlxSprite;
var fade:FlxSprite;

var creditCam:FlxCamera = null;

var creditsStarted:Bool = false;
var creditsEnded:Bool = false;
var ending:Bool = false;

var videoHandler:Script = importScript('data/scripts/VideoSpriteHandler');
var bubbleTrans:FlxVideoSprite = videoHandler.call("createVideo", ["bubbleTrans", []]);

var totalTimer:Float = FlxG.random.float(100, 1000);

function create() {
    var songName:String = PlayState.SONG.meta.name.toLowerCase();
    var data:Dynamic = FlxG.save.data.loadedTcards.get(songName);

    creditCam = new FlxCamera();
    creditCam.bgColor = FlxColor.TRANSPARENT;
    FlxG.cameras.add(creditCam, false);

    bgSprite = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/bg'));
    bgSprite.updateHitbox();
    bgSprite.screenCenter();
    addCreditSprite(bgSprite);

    guater = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/guater'));
    guater.scale.set(0.7, 0.7);
    guater.alpha = 0.3;
    guater.updateHitbox();
    guater.screenCenter();
    addCreditSprite(guater);

    if (Options.gameplayShaders) {
        water = new CustomShader("waterDistortion");
        water.strength = 0.5;
        guater.shader = water;
        bgSprite.shader = water;
    }

    function createSection(label:String, field:Array<String>) {
        var namesStr:String = (field != null && field.length > 0) ? field.join("\n") : "";

        var t = new FlxText(0, 0, 0, label);
        t.setFormat(Paths.font("KrabbyPatty.otf"), 45, 0x4646fa, "center");
        t.updateHitbox();

        var n = new FlxText(0, 0, 0, namesStr);
        n.setFormat(Paths.font("KrabbyPatty.otf"), 80, 0x4646fa, "center");
        n.updateHitbox();

        var gap:Float = 20;
        var totalHeight:Float = t.height + gap + n.height;
        var initY:Float = (FlxG.height / 2) - (totalHeight / 2);

        t.y = initY;
        n.y = t.y + t.height + gap;

        t.screenCenter(FlxAxes.X);
        t.x -= 50;
        n.x = t.x + (t.width / 2) - (n.width / 2) + 35;

        t.angle = -10;
        n.angle = -10;
        t.alpha = 0;
        n.alpha = 0;

        addCreditSprite(t);
        addCreditSprite(n);

        return {title: t, names: n};
    }

    var musicData = createSection("MUSIC", data?.musicians);
    musicTitle = musicData.title;
    musicNames = musicData.names;

    var artData = createSection("ART", data?.artists);
    artTitle = artData.title;
    artNames = artData.names;

    var codeData = createSection("CODING", data?.coders);
    codeTitle = codeData.title;
    codeNames = codeData.names;

    var chartData = createSection("CHART", data?.charters);
    chartTitle = chartData.title;
    chartNames = chartData.names;

    var photographerData = createSection("PHOTOGRAPHER", ["Nefe_l3"]);
    photographerTitle = photographerData.title;
    photographerNames = photographerData.names;

    portrait = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/' + songName));
    portrait.screenCenter();
    addCreditSprite(portrait);

    fade = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
    addCreditSprite(fade);

    bubbleTrans.shader = green;
    bubbleTrans.visible = false;
    bubbleTrans.cameras = [creditCam];

    cleanupCover = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
    cleanupCover.alpha = 0;
    cleanupCover.cameras = [creditCam];
    add(cleanupCover);
}

function onSongStart() {
    if (creditsStarted || creditsEnded || ending) return;

    creditsStarted = true;
    startCredits();
}

function startCredits() {
    if (creditsEnded || ending) return;

    FlxTween.tween(fade, {alpha: 0}, 0.6, {
        onComplete: function(_) {
            if (creditsEnded || ending) return;

            FlxTween.tween(fade, {alpha: 1}, 0.5, {
                startDelay: 1.5,
                onComplete: function(_) {
                    if (creditsEnded || ending) return;

                    portrait.alpha = 0;
                    musicTitle.alpha = 1;
                    musicNames.alpha = 1;

                    FlxTween.tween(fade, {alpha: 0}, 0.4, {
                        onComplete: function(_) {
                            if (creditsEnded || ending) return;

                            FlxTween.tween(musicTitle, {alpha: 0}, 0.4, {startDelay: 1.8});
                            FlxTween.tween(musicNames, {alpha: 0}, 0.4, {startDelay: 1.8});

                            FlxTween.tween(artTitle, {alpha: 1}, 0.4, {startDelay: 2.2});
                            FlxTween.tween(artNames, {alpha: 1}, 0.4, {
                                startDelay: 2.2,
                                onComplete: function(_) {
                                    if (creditsEnded || ending) return;

                                    FlxTween.tween(artTitle, {alpha: 0}, 0.4, {startDelay: 1.8});
                                    FlxTween.tween(artNames, {alpha: 0}, 0.4, {startDelay: 1.8});

                                    FlxTween.tween(codeTitle, {alpha: 1}, 0.4, {startDelay: 2.2});
                                    FlxTween.tween(codeNames, {alpha: 1}, 0.4, {
                                        startDelay: 2.2,
                                        onComplete: function(_) {
                                            if (creditsEnded || ending) return;

                                            FlxTween.tween(codeTitle, {alpha: 0}, 0.4, {startDelay: 1.8});
                                            FlxTween.tween(codeNames, {alpha: 0}, 0.4, {startDelay: 1.8});

                                            FlxTween.tween(chartTitle, {alpha: 1}, 0.4, {startDelay: 2.2});
                                            FlxTween.tween(chartNames, {alpha: 1}, 0.4, {
                                                startDelay: 2.2,
                                                onComplete: function(_) {
                                                    if (creditsEnded || ending) return;

                                                    FlxTween.tween(chartTitle, {alpha: 0}, 0.4, {startDelay: 1.8});
                                                    FlxTween.tween(chartNames, {alpha: 0}, 0.4, {startDelay: 1.8});

                                                    FlxTween.tween(photographerTitle, {alpha: 1}, 0.4, {startDelay: 2.2});
                                                    FlxTween.tween(photographerNames, {alpha: 1}, 0.4, {
                                                        startDelay: 2.2,
                                                        onComplete: function(_) {
                                                            if (creditsEnded || ending) return;

                                                            FlxG.sound.play(Paths.sound('bubbles'), 2);

                                                            FlxTween.tween(fade, {alpha: 1}, 0.6, {
                                                                startDelay: 1.5,
                                                                onStart: function(_) {
                                                                    if (creditsEnded || ending) return;

                                                                    bubbleTrans.cameras = [creditCam];
                                                                    bubbleTrans.play();
                                                                    add(bubbleTrans);

                                                                    new FlxTimer().start(0.05, function(tmr:FlxTimer) {
                                                                        if (!creditsEnded && !ending) {
                                                                            bubbleTrans.visible = true;
                                                                        }
                                                                    });
                                                                },
                                                                onComplete: function(_) {
                                                                    if (creditsEnded || ending) return;

                                                                    new FlxTimer().start(1.0, function(tmr:FlxTimer) {
                                                                        if (!creditsEnded && !ending) endCredits();
                                                                    });
                                                                }
                                                            });
                                                        }
                                                    });
                                                }
                                            });
                                        }
                                    });
                                }
                            });
                        }
                    });
                }
            });
        }
    });
}

function addCreditSprite(spr:FlxSprite) {
    spr.cameras = [creditCam];
    add(spr);
}

function getCreditSprites():Array<FlxSprite> {
    return [
        bgSprite, guater, portrait, fade,
        musicTitle, musicNames,
        artTitle, artNames,
        codeTitle, codeNames,
        chartTitle, chartNames,
        photographerTitle, photographerNames
    ];
}

function onSubstateOpen(event) {}

function onSubstateClose(event) {
    if (creditsEnded || creditCam == null) return;

    if (!FlxG.cameras.list.contains(creditCam)) {
        FlxG.cameras.add(creditCam, false);
    }

    for (spr in getCreditSprites()) {
        if (spr != null) spr.cameras = [creditCam];
    }

    if (bubbleTrans != null) {
        bubbleTrans.cameras = [creditCam];
    }
}


function update(elapsed:Float) {
    if (water != null) water.time = (totalTimer += elapsed);

    if (!creditsEnded && FlxG.keys.justPressed.ENTER) {
        ending = true;

        for (spr in getCreditSprites()) {
            if (spr != null) FlxTween.cancelTweensOf(spr);
        }

        cleanupCredits();

        jumpToStep(140);
    }
}


function endCredits() {
    if (creditsEnded || ending) return;

    ending = true;

    for (spr in getCreditSprites()) {
        if (spr != null) FlxTween.cancelTweensOf(spr);
    }

    if (cleanupCover != null) {
        remove(cleanupCover);
        cleanupCover.alpha = 0;
        cleanupCover.cameras = [creditCam];
        add(cleanupCover);

        FlxTween.tween(cleanupCover, {alpha: 1}, 0.15, {
            onComplete: function(_) {
                cleanupCredits();
            }
        });
    } else {
        cleanupCredits();
    }
}

function cleanupCredits() {
    if (creditsEnded) return;

    creditsEnded = true;

    if (bubbleTrans != null) {
        bubbleTrans.stop();
        remove(bubbleTrans);
        bubbleTrans.destroy();
        bubbleTrans = null;
    }

    for (spr in getCreditSprites()) {
        if (spr != null) {
            remove(spr);
            spr.destroy();
        }
    }

    if (creditCam != null && FlxG.cameras.list.contains(creditCam)) {
        FlxG.cameras.remove(creditCam, true);
    }

    creditCam = null;

    if (cleanupCover != null) {
        remove(cleanupCover);
        cleanupCover.destroy();
        cleanupCover = null;
    }
}

function destroy() {
    if (!creditsEnded) cleanupCredits();
}


function jumpToStep(step:Int) {
    var newTime:Float = getStepTime(step);

    // Seek the instrumental.
    if (FlxG.sound.music != null)
        FlxG.sound.music.time = newTime;

    // Seek vocals.
    for (strumLine in PlayState.instance.strumLines.members) {
        if (strumLine.vocals != null)
            strumLine.vocals.time = newTime;
    }

    // Update timing.
    Conductor.songPosition = newTime;

    // Regenerate receptors without deleting events.
    for (strumLine in PlayState.instance.strumLines.members) {
        strumLine.generate(strumLine.data, newTime);
    }
}

function getStepTime(step:Int):Float {
    return step * Conductor.stepCrochet; 
}