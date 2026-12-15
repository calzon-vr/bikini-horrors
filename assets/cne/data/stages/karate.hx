import flixel.input.keyboard.FlxKey;
import openfl.display.BlendMode;

var camStrumOpp:FlxCamera;
var camStrumMtt:FlxCamera;
var camStrumPly:FlxCamera;
var blackOverlay:FlxSprite;
var mattFirstX:Float;
var matt;
var elespiritu;
var zarriornight;

var espiritoso:Bool = false;
var canShake:Bool;
var verySHAKE:Bool;
var use6KControls:Bool = false;

function postCreate() {
    matt = strumLines.members[2].characters[0];
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;
    scoreTxt.alpha = 0;
    accuracyTxt.alpha = 0;
    missesTxt.alpha = 0;
    missesTxt.alpha = 0;

    jeepeta.cameras = [camHUD];
    jeepeta.alpha = 0;

    mattFirstX = matt.x;
    matt.x -= 2000;

    camStrumOpp = new HudCamera();
    camStrumOpp.bgColor = 0;
    FlxG.cameras.add(camStrumOpp, false);
    strumLines.members[0].cameras = [camStrumOpp];
    camStrumOpp.alpha = 0;

    camStrumMtt = new HudCamera();
    camStrumMtt.bgColor = 0;
    FlxG.cameras.add(camStrumMtt, false);
    strumLines.members[2].cameras = [camStrumMtt];
    camStrumMtt.alpha = 0;
    camStrumMtt.x = -200;

    camStrumPly = new HudCamera();
    camStrumPly.bgColor = 0;
    FlxG.cameras.add(camStrumPly, false);
    strumLines.members[1].cameras = [camStrumPly];
    camStrumPly.alpha = 0;
    camStrumPly.x += 200;

    camStrumOpp.downscroll = PlayState.instance.downscroll;
    camStrumMtt.downscroll = PlayState.instance.downscroll;
    camStrumPly.downscroll = PlayState.instance.downscroll;

    ibg.alpha = 0;
    imontes.alpha = 0;
    isand.alpha = 0;
    ifloor.alpha = 0;

    // 4 Key pos
    strumLines.members[1].members[0].x = 535;
    strumLines.members[1].members[1].x = 649;
    strumLines.members[1].members[4].x = 647;
    strumLines.members[1].members[5].x = 759;
    strumLines.members[1].members[2].x = 759;
    strumLines.members[1].members[3].x = 873;


    var playerLine = strumLines.members[1];

    for (strum in playerLine.members)
    {
        var lane = strum.ID;
        var sixKeyName = "6k" + lane;

        strum.getPressed = function(line)
        {
            if (use6KControls)
                return line.controls.getPressed(sixKeyName);

            return switch (lane)
            {
                case 0: line.controls.NOTE_LEFT;
                case 1: line.controls.NOTE_DOWN;
                case 2: line.controls.NOTE_UP;
                case 3: line.controls.NOTE_RIGHT;
                default: false;
            };
        };

        strum.getJustPressed = function(line)
        {
            if (use6KControls)
                return line.controls.getJustPressed(sixKeyName);

            return switch (lane)
            {
                case 0: line.controls.NOTE_LEFT_P;
                case 1: line.controls.NOTE_DOWN_P;
                case 2: line.controls.NOTE_UP_P;
                case 3: line.controls.NOTE_RIGHT_P;
                default: false;
            };
        };

        strum.getJustReleased = function(line)
        {
            if (use6KControls)
                return line.controls.getJustReleased(sixKeyName);

            return switch (lane)
            {
                case 0: line.controls.NOTE_LEFT_R;
                case 1: line.controls.NOTE_DOWN_R;
                case 2: line.controls.NOTE_UP_R;
                case 3: line.controls.NOTE_RIGHT_R;
                default: false;
            };
        };
    }

    
    zarriornight = strumLines.members[1].characters[1];
    boyfriend.singAnims = [
        "singLEFT",
        "singDOWN",
        "singUP",
        "singRIGHT",
        "singEXTRA1",
        "singEXTRA2"
    ];
    zarriornight.singAnims = [
        "singLEFT",
        "singDOWN",
        "singUP",
        "singRIGHT",
        "singEXTRA1",
        "singEXTRA2"
    ];
    zarriornight.visible = false;

    elespiritu = strumLines.members[1].characters[2];
    elespiritu.blend = BlendMode.ADD;
    elespiritu.alpha = 0;
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 10:
            round2.cameras = [camHUD];
            strumLines.members[1].members[4].alpha = 0;
            strumLines.members[1].members[5].alpha = 0;
        case 64:
            blackOverlay.alpha = 0;
        case 117:
            healthBar.alpha = 1;
            healthBarBG.alpha = 1;
            iconP1.alpha = 1;
            iconP2.alpha = 1;
            scoreTxt.alpha = 1;
            accuracyTxt.alpha = 1;
            missesTxt.alpha = 1;
            FlxTween.tween(healthBar, {alpha : 1}, .75);
            FlxTween.tween(healthBarBG, {alpha : 1}, .75);
            FlxTween.tween(iconP1, {alpha : 1}, .75);
            FlxTween.tween(iconP2, {alpha : 1}, .75);
            FlxTween.tween(scoreTxt, {alpha : 1}, .75);
            FlxTween.tween(accuracyTxt, {alpha : 1}, .75);
            FlxTween.tween(missesTxt, {alpha : 1}, .75);
            FlxTween.tween(camStrumOpp, {alpha : 1}, .75);
            FlxTween.tween(camStrumPly, {alpha : 1}, .75);

        case 438:
            FlxTween.tween(matt, {x : mattFirstX}, 1, {ease: FlxEase.expoOut});

        case 443, 890, 1585:
            FlxTween.tween(camStrumOpp, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumMtt, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
        case 737, 1057:
            FlxTween.tween(camStrumOpp, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumMtt, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});

        case 705:
            FlxTween.tween(matt, {x : matt.x + 200}, .1, {ease: FlxEase.quadOut});
        case 711:
            FlxTween.tween(matt, {x : matt.x - 150}, .5, {ease: FlxEase.quadOut});
        case 717:
            FlxTween.tween(matt, {y : matt.y - 100}, .33, {ease: FlxEase.expoOut, onComplete:function(_){
                FlxTween.tween(matt, {y : matt.y + 100}, .2, {ease: FlxEase.expoOut});
            }});
        case 721:
            FlxTween.tween(matt, {x : matt.x + 200}, .2, {ease: FlxEase.quadOut});
        case 725:
            FlxTween.tween(matt, {y : matt.y - 150}, .33, {ease: FlxEase.expoOut});
        case 729:
            FlxTween.tween(matt, {y : matt.y + 150}, .25, {ease: FlxEase.quadOut});
        case 733:
            FlxTween.tween(matt, {x : matt.x - 250}, .4, {ease: FlxEase.quadOut, onComplete:function(_){
                matt.x = 400;
                matt.y = 130;
            }});
        case 1313:
            camHUD.alpha = 0;
            camStrumOpp.alpha = 0;
            camStrumPly.alpha = 0;
        case 1342:
            FlxTween.tween(camStrumOpp, {alpha : 1}, 4, {ease: FlxEase.quadOut});
            FlxTween.tween(camHUD, {alpha : 1}, 4, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 1}, 4, {ease: FlxEase.quadOut});
        case 1825:
            canShake = true;
        case 2766:
            FlxTween.tween(camHUD, {alpha : 0}, .66, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 0}, .66, {ease: FlxEase.quadOut});
        case 2785:
            FlxTween.tween(camHUD, {alpha : 1}, .33, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 1}, .33, {ease: FlxEase.quadOut});
        case 3025:
            sol.alpha = 0;
            torre.alpha = 0;
            montes.alpha = 0;
            montes2.alpha = 0;
            suelo.alpha = 0;
            suelo2.alpha = 0;
            
            ibg.alpha = 1;
            imontes.alpha = 1;
            isand.alpha = 1;
            ifloor.alpha = 1;
            verySHAKE = true;
            matt.x -= 390;
            matt.y -= 30;
            zarriornight.visible = true;
            bf.visible = false;

            FlxTween.tween(round2, {alpha : 1}, .2, {ease: FlxEase.quadOut});
            FlxTween.tween(round2, {y : round2.y - 125}, 1, {ease: FlxEase.quadOut});
        case 3035:
            FlxTween.tween(round2, {alpha : 0}, .5, {ease: FlxEase.quadOut});
        case 3421:
            FlxTween.tween(elespiritu, {alpha : 1}, .5, {ease: FlxEase.quadOut});
        case 3546:
            canShake = false;
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.quadOut});
            FlxTween.tween(camStrumPly, {alpha : 0}, 1, {ease: FlxEase.quadOut});
        case 3554:
            FlxTween.tween(elespiritu, {alpha : 0}, .5, {ease: FlxEase.quadOut});
        case 3721:
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.quadOut});
            jeepeta.alpha = 1;
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            iconP1.alpha = 0;
            iconP2.alpha = 0;
            scoreTxt.alpha = 0;
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
            missesTxt.alpha = 0;
    }
    if (FlxG.save.data.mech == true) { //NO MECHANICS
        switch (curStep) {
            case 2766:
                FlxTween.tween(camStrumOpp, {alpha : 0}, .66, {ease: FlxEase.quadOut});
            case 2785:
                FlxTween.tween(camStrumOpp, {alpha : 1}, .33, {ease: FlxEase.quadOut});
            case 3546, 3701:
                FlxTween.tween(camStrumOpp, {alpha : 0}, 1, {ease: FlxEase.quadOut});
            case 3625:
                FlxTween.tween(camStrumOpp, {alpha : 1}, .5, {ease: FlxEase.quadOut});
        }
    } else {
        switch (curStep) {
            case 1841:
                use6KControls = true;
                FlxTween.tween(camStrumMtt, {alpha : 0, x : -200}, .45);
                FlxTween.tween(comboGroup, {x : 115}, .55, {ease: FlxEase.expoOut});
                FlxTween.tween(camStrumPly, {x : camStrumPly.x - 310}, .5, {ease: FlxEase.expoOut});
                for (i in strumLines.members[1].members) {
                    if (i == strumLines.members[1].members[0]) {
                        FlxTween.tween(i, {x : 425}, .5, {ease: FlxEase.expoOut});
                    }else if (i == strumLines.members[1].members[1]) {
                        FlxTween.tween(i, {x : 539}, .5, {ease: FlxEase.expoOut});
                    }else if (i == strumLines.members[1].members[2]) {
                        FlxTween.tween(i, {x : 869}, .5, {ease: FlxEase.expoOut});
                    }else if (i == strumLines.members[1].members[3]) {
                        FlxTween.tween(i, {x : 983}, .5, {ease: FlxEase.expoOut});
                    }else if (i == strumLines.members[1].members[4]) {
                        FlxTween.tween(i, {alpha : 1}, .5, {ease: FlxEase.expoOut});
                        FlxTween.tween(i, {x : 647}, .5, {ease: FlxEase.expoOut});
                    }else if (i == strumLines.members[1].members[5]) {
                        FlxTween.tween(i, {alpha : 1}, .5, {ease: FlxEase.expoOut});
                        FlxTween.tween(i, {x : 759}, .5, {ease: FlxEase.expoOut});
                    }
                }
                new FlxTimer().start(0.52, function(tmr) {
                    show6KKeybinds(strumLines.members[1]);
                });
                case 2401, 2913, 3201:
                    FlxTween.tween(camStrumOpp, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
                    FlxTween.tween(camStrumMtt, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
                case 1841, 2529, 3041, 3297:
                    FlxTween.tween(camStrumOpp, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
                    FlxTween.tween(camStrumMtt, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            case 1880:
                camStrumOpp.visible = false;
                camStrumMtt.visible = false;
        }
    }
}

function onNoteHit(event) {
    if (event.character != bf)
    {
        if (!canShake) return;

        var damage:Float = verySHAKE ? 0.02 : 0.01;
        var shakeIntensity:Float = verySHAKE ? 0.0045 : 0.0015;

        FlxG.camera.shake(shakeIntensity, 0.1);
        if (FlxG.save.data.mech != true) {
            health = Math.max(0.32, health - damage);
        }
    }
}

function onNoteCreation(event) {
    if (FlxG.save.data.mech != true) return;

    var note = event.note;

    if (note == null || note.strumLine == null) return;
    if (note.strumLine.members.length != 6) return;

    if (note.noteData != 4 && note.noteData != 5) return;

    if (note.isSustainNote && note.sustainParent != null) {
        note.noteData = note.sustainParent.noteData;
        event.strumID = note.noteData;
        return;
    }

    var originalID = note.noteData;
    var target = originalID == 4 ? 0 : 3;
    var fallback = originalID == 4 ? 1 : 2;

    var chartLine = PlayState.SONG.strumLines[event.strumLineID];

    if (chartLine == null || chartLine.notes == null) return;

    var sortedNotes = chartLine.notes.copy();

    sortedNotes.sort(function(a, b) {
        return a.time < b.time ? -1 : (a.time > b.time ? 1 : 0);
    });

    var previousLane = -1;
    var result = -1;

    for (i in 0...sortedNotes.length) {
        var current = sortedNotes[i];

        if (current == null) continue;

        var currentLane = current.id;

        if (currentLane == 4 || currentLane == 5) {
            var currentTarget = currentLane == 4 ? 0 : 3;
            var currentFallback = currentLane == 4 ? 1 : 2;

            var occupied = previousLane == currentTarget;

            for (other in sortedNotes) {
                if (other == current) continue;

                if (other.id == currentTarget && other.time == current.time) {
                    occupied = true;
                    break;
                }
            }

            if (i + 1 < sortedNotes.length) {
                var next = sortedNotes[i + 1];

                if (next.id == currentTarget && next.time != current.time)
                    occupied = true;
            }

            currentLane = occupied ? currentFallback : currentTarget;
        }

        previousLane = currentLane;

        if (current.id == originalID && current.time == note.strumTime) {
            result = currentLane;
            break;
        }
    }

    if (result != -1) {
        note.noteData = result;
        event.strumID = result;
    }
}

function show6KKeybinds(strumGroup) {
    var order = [0, 1, 4, 5, 2, 3];

    var positions = [
        425,
        539,
        869,
        983,
        647,
        759
    ];

    for (i in 0...order.length) {
        var lane = order[i];

        new FlxTimer().start(i * 0.12, function(tmr) {
            spawn6KKeybind(strumGroup, lane, positions[lane]);
        });
    }

    if (FlxG.save.data.clearedSongs.indexOf("rempalago") != -1)
        return;

    new FlxTimer().start(1.05, function(tmr) {
        var warning = new FunkinText(0, 0, 618, "SET YOUR KEYBINDS", 48, true);

        warning.font = Paths.font("KrabbyPatty.otf");
        warning.color = FlxColor.WHITE;
        warning.borderSize = 2;
        warning.borderColor = FlxColor.BLACK;
        warning.alignment = "center";
        warning.antialiasing = true;
        warning.updateHitbox();

        warning.x = (FlxG.width - 618) / 2 + 105;

        var strumY = strumGroup.members[0].y;

        var targetY = strumY + 175;

        warning.y = strumY;
        warning.angle = 12;
        warning.alpha = 0;

        warning.cameras = strumGroup.cameras;

        var state = PlayState.instance;
        var layer = state.members.indexOf(strumLines);

        if (layer >= 0)
            state.insert(layer, warning);
        else
            state.add(warning);

        FlxTween.tween(warning, {y: targetY, angle: 0, alpha: 1}, 0.65, {ease: FlxEase.expoOut, onComplete: function(tween){
                new FlxTimer().start(1.8, function(tmr) {
                    FlxTween.tween(warning, {y: targetY + 25, alpha: 0}, 0.65, {ease: FlxEase.quadIn, onComplete: function(tween){
                            state.remove(warning, true);
                            warning.destroy();
                    }});
                });
        }});
    });
}

function spawn6KKeybind(strumGroup, lane:Int, posX:Float) {
    var strum = strumGroup.members[lane];

    if (strum == null)
        return;

    var saveName = "control_6k" + lane;

    var key1 = Reflect.getProperty(FlxG.save.data, "P1_" + saveName);
    var key2 = Reflect.getProperty(FlxG.save.data, "P2_" + saveName);

    var firstKey = "?";
    var secondKey = "";

    if (key1 != null && key1 > 0) {
        var result = FlxKey.toStringMap.get(cast key1);
        if (result != null)
            firstKey = result;
    }

    if (key2 != null && key2 > 0) {
        var result = FlxKey.toStringMap.get(cast key2);

        if (result != null && result != firstKey)
            secondKey = result;
    }

    var state = PlayState.instance;

    var finalX = posX;
    var finalY = strumGroup.members[lane].y + 120;

    var label1 = new FunkinText(0, 0, 180, firstKey, 30, true);

    label1.font = Paths.font("KrabbyPatty.otf");
    label1.color = FlxColor.WHITE;
    label1.borderSize = 2;
    label1.borderColor = FlxColor.BLACK;
    label1.alignment = "center";
    label1.antialiasing = true;
    label1.updateHitbox();

    label1.x = finalX + (112 - label1.width) / 2;
    label1.y = finalY - 25;
    label1.angle = 180;
    label1.alpha = 0;
    label1.cameras = strumGroup.cameras;

    var label2 = null;

    if (secondKey != "") {
        label2 = new FunkinText(0, 0, 180, secondKey, 20, true);

        label2.font = Paths.font("KrabbyPatty.otf");
        label2.color = FlxColor.WHITE;
        label2.borderSize = 2;
        label2.borderColor = FlxColor.BLACK;
        label2.alignment = "center";
        label2.antialiasing = true;
        label2.updateHitbox();

        label2.x = finalX + (112 - label2.width) / 2;
        label2.y = finalY + 5;
        label2.angle = 180;
        label2.alpha = 0;
        label2.cameras = strumGroup.cameras;
    }

    var layer = state.members.indexOf(strumLines);

    if (layer >= 0) {
        state.insert(layer, label1);

        if (label2 != null)
            state.insert(layer, label2);
    } else {
        state.add(label1);

        if (label2 != null)
            state.add(label2);
    }

    FlxTween.tween(label1, {y: finalY, angle: 0, alpha: 1}, 0.38, {ease: FlxEase.expoOut});

    if (label2 != null) {
        FlxTween.tween(label2, {y: finalY + 30, angle: 0, alpha: 1}, 0.38, {ease: FlxEase.expoOut});
    }

    new FlxTimer().start(3, function(tmr) {
        FlxTween.tween(label1, {alpha: 0, y: finalY + 30}, 0.55, {ease: FlxEase.quadIn, onComplete: function(tween){
                state.remove(label1, true);
                label1.destroy();
            }});

        if (label2 != null) {
            FlxTween.tween(label2, {alpha: 0, y: finalY + 60}, 0.55, {ease: FlxEase.quadIn, onComplete: function(tween){
                    state.remove(label2, true);
                    label2.destroy();
                }});
        }});
}