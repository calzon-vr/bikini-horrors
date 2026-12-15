import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.FlxSprite;
import flixel.util.FlxColor;

var startSabotageStep:Int = false;
var doSabotage:Bool = false;
var isDemon:Bool = true;

function postCreate(){
    camHUD.alpha = 0;
    blackCover.alpha = 1;
    purple.alpha = 0;
    isDemon = FlxG.random.bool();
}

function onCountdown(event) {
    event.scale = 0.5;
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 0:
            FlxTween.tween(blackCover, {alpha : 0}, 0.5);
        case 16:
            FlxTween.tween(sun, {angle : 359}, 1.5, {ease: FlxEase.backInOut});
        case 20:
            amongBird.scale.set(0.25,0.25);
            FlxTween.tween(amongBird, {x: -amongBird.x}, 1.5);       
        case 118:
            FlxTween.tween(camHUD, {alpha : 1}, 0.5);
        case 256:
            greenWalk();
        case 400:
            handleCheezit();
        case 640:
            yellowAppear();
        case 698:
            yellowWave();
        case 736:
            handleGun();
            FlxTween.tween(boyfriend, {y: boyfriend.y - 200}, 0.3, {ease: FlxEase.quartOut, onComplete: function(){
                FlxTween.tween(boyfriend, {y: boyfriend.y + 200}, 0.2,{ease:FlxEase.quartIn});
            }});
        case 744:
            yellowRun();
        case 976:
            FlxTween.tween(report, {alpha : 1}, 0.33, {ease:FlxEase.expoIn});
            blackCover.alpha = 1;
            camHUD.alpha = 0;
        case 980:
            yellow_walk.alpha = 0;
            sky2.alpha = 1;
            sandy_back.alpha = 1;
            table.alpha = 1;
            treeMeeting.alpha = 1;
            bluezerMeeting.alpha = 1;
        case 1004:
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
            scoreTxt.alpha = 0;
            iconP1.alpha = 0;
            iconP2.alpha = 0;
            report.alpha = 0;
            blackCover.alpha = 0;
            camHUD.alpha = 1;
            gf.alpha = 0;
            useCup = true;
            createChatMessage("red", "Sorry, missclick", 2.0);
            treeMeeting.playAnim("idle", true);
            bluezerMeeting.playAnim("idle",true);
        case 1020:
            treeMeeting.playAnim("point", true);
            createChatMessage("tree", "anyone wanna blow bubbles w me", 2.0);
        case 1036:
            createChatMessage("bf", "IGNORE EVERYTHING RED SAYS\nI DIDN'T DO ANYTHING", 2.0);
        case 1054:
            createChatMessage("bluezer", "what", .66);
            bluezerMeeting.playAnim("what",true);
        case 1060:
            treeMeeting.playAnim("reset_idle", true);
        case 1064:
            createChatMessage("cabrona", "GUYS THIS IS SERIOUS.", 1);
        case 1068:
            treeMeeting.playAnim("poke", true);
        case 1072:
            createChatMessage("mahyo", "I saw Teal Kill Teal in Lobby", 2);
        case 1076:
            bluezerMeeting.playAnim("reset_idle",true);
        case 1078:
            bluezerMeeting.playAnim("idle",true);
        case 1092:
            createChatMessage("mahyo", "Holabob licked my dog\nand i dont know hwo to feel.", 1);
        case 1100:
            treeMeeting.playAnim("reset_idle", true);
        case 1106:
            createChatMessage("bluezer", "????????", 1);
            bluezerMeeting.playAnim("huh",true);
        case 1110:
            createChatMessage("leegee", "Can we just vote maroon", 1.15);
        case 1112:
            bluezerMeeting.playAnim("left_huh",true);
        case 1116:
            bluezerMeeting.playAnim("huh",true);
        case 1118:
            createChatMessage("leegee", "wait no pink.", 2);
            bluezerMeeting.playAnim("left_huh",true);
        case 1120:
            bluezerMeeting.playAnim("huh",true);
        case 1122:
            createChatMessage("leegee", "what color even is that", 1);
        case 1124:
            bluezerMeeting.playAnim("whatever",true);
        case 1136:
            createChatMessage("tree", "Anyone. please.", .66);
            treeMeeting.playAnim("sad", true);
        case 1140:
            bluezerMeeting.playAnim("reset_idle",true);
        case 1142:
            bluezerMeeting.playAnim("idle",true);
        case 1144:
            treeMeeting.playAnim("sad_point", true);
        case 1146:
            createChatMessage("holabob", "Uh guys.", 2.0);
        case 1152:
            createChatMessage("purp", "sorry was afk", 2);
        case 1170:
            createChatMessage("holabob", "I got stuck in the textbox", 2);
        case 1180:
            treeMeeting.playAnim("sad_poke", true);
        case 1184:
            createChatMessage("mahyo", "need help? if youd like,\ni can cover the basics of how to make\na joke, general comedy, and\neven the best medicine.", 2);
        case 1192:
            createChatMessage("cheezit", "you guys heard of top 10 among us pranks", 2);
        case 1208:
            createChatMessage("purp", "What I miss", 2);
        case 1216:
            createChatMessage("bluezer", "we all gon die", 2);
            bluezerMeeting.playAnim("die",true);
            treeMeeting.playAnim("sad", true);
        case 1224:
            createChatMessage("cheezit", "purple nothing happened", 2);
        case 1228:
            createChatMessage("cabrona", "GUYS. WE NEED TO VOTE.", 2);
        case 1252:
            FlxTween.tween(camGame, { angle: 360 }, 0.6, {ease: FlxEase.expoIn, onComplete: function(a){
                camGame.angle = 0;
                useCup = false;
                cup.alpha = 0;
            }}
            );
        case 1406:
            FlxTween.tween(camHUD, {alpha : 1}, 0.25, {ease:FlxEase.expoIn});
            sky2.alpha = 0;
            sandy_back.alpha = 0;
            table.alpha = 0;
            gf.alpha = 1;
            treeMeeting.alpha = 0;
            bluezerMeeting.alpha = 0;
            activateChaoticBouncing(true);
            handleTreeAndPurple();
            purple.alpha = 1;
            tree.alpha = 1;
            handleCaptain();
            startSabotageStep = curStep;
            doSabotage = true;
        case 1445:
            handleKevinAndBlack();
        case 1614:
            handleGrannyAndFreddy();
        case 1600:
            if (!isDemon)
                handleSmall();
            else handleJosuke();
        case 1650:
            handleGoat();
        case 1640:
            handleRamAndGoggles();
        case 1660:
            FlxTween.tween(gf, {alpha:0}, 2);
        case 1686:
            if (!isDemon)
                handleHola();
            else
                handleDemon();
        case 2038:
            doSabotage = false;
            defeat.alpha = 1;
        case 2214:
            blackCover.alpha = 1;
            FlxTween.tween(camHUD, {alpha : 0}, 0.5, {ease:FlxEase.expoIn});
    }
    if (doSabotage && (curStep - startSabotageStep) % 16 == 0)
        triggerSabotage();
}

function update(elapsed:Float) {
    //trace(camGame.scroll.x, camGame.scroll.y);
    //trace(yellow.animation.getNames());
    if (isRamActive)
        updateGoggles(elapsed);
}

var activeChatGroup:FlxSpriteGroup = null;

function createChatMessage(iconName:String, messageText:String, duration:Float = 3.0):Void {
    // Remove previous dialogue
    if (activeChatGroup != null) {
        FlxTween.cancelTweensOf(activeChatGroup);
        activeChatGroup.kill();
        activeChatGroup.destroy();
        activeChatGroup = null;
    }

    var bgWidth:Int = 775;
    var bgHeight:Int = 118;
    var iconSize:Int = 92;
    var fontSize:Int = 30;
    var textColor:Int = 0xFF000000;
    var leftPadding:Int = 21;
    var spacing:Int = 21;

    var bgSprite = new FlxSprite();
    bgSprite.loadGraphic(Paths.image("missclick/diag"));
    bgSprite.setGraphicSize(bgWidth, bgHeight);
    bgSprite.updateHitbox();
    bgSprite.antialiasing = true;

    var icon = new FlxSprite();
    icon.loadGraphic(Paths.image('missclick/' + iconName));

    // Scale icon
    var scale:Float = Math.min(iconSize / icon.width, iconSize / icon.height);
    icon.scale.set(scale, scale);
    icon.updateHitbox();
    icon.antialiasing = true;

    // Text
    var maxTextWidth:Int = bgWidth - (leftPadding + iconSize + spacing + 25);
    var text = new FlxText(0, 0, maxTextWidth, messageText, fontSize);
    var fontPath = Paths.font("KrabbyPatty.otf");
    text.setFormat(fontPath, fontSize, textColor);
    text.updateHitbox();
    text.antialiasing = true;

    var iconY:Float = (bgHeight - icon.height) / 2;
    icon.setPosition(leftPadding, iconY);

    var textY:Float = (bgHeight - text.height) / 2;
    text.setPosition(leftPadding + iconSize + spacing, textY);

    var chatGroup = new FlxSpriteGroup();
    chatGroup.add(bgSprite);
    chatGroup.add(icon);
    chatGroup.add(text);

    activeChatGroup = chatGroup;

    // Center horizontally and position relative to the screen bottom
    var targetX:Float = (FlxG.width - bgWidth) / 2;
    var bottomMargin:Float = 20;
    var targetY:Float = FlxG.height - bgHeight - bottomMargin;

    chatGroup.setPosition(targetX, FlxG.height);
    chatGroup.alpha = 0;

    // Entrance animation
    FlxTween.tween(chatGroup, {alpha: 1}, 0.1);
    FlxTween.tween(chatGroup, {y: targetY - 12}, 0.15, {
        ease: FlxEase.cubeOut,
        onComplete: function(_) {
            FlxTween.tween(chatGroup, {y: targetY}, 0.1, {
                ease: FlxEase.elasticOut
            });
        }
    });

    // Exit animation
    FlxTween.tween(chatGroup, {alpha: 0}, 0.2, {
        startDelay: duration,
        ease: FlxEase.cubeIn,
        onComplete: function(_) {
            chatGroup.kill();
            chatGroup.destroy();

            if (activeChatGroup == chatGroup) {
                activeChatGroup = null;
            }
        }
    });

    PlayState.instance.add(chatGroup);
    chatGroup.cameras = [PlayState.instance.camHUD];
}


function greenWalk(){
    green.playAnim("walk");
    FlxTween.tween(green, {x : - green.x}, 15);
}

function yellowAppear() {
    yellow_walk.playAnim("walk");
    FlxTween.tween(yellow_walk, {x : -520}, 4, {onComplete: function() {
        yellow_walk.playAnim("idle");
    }});
}

function yellowWave() {
    yellow_walk.playAnim("wave");
}

function yellowRun(){
    yellow_walk.playAnim("run");
    FlxTween.tween(yellow_walk, {x : -470}, 0.25, {ease:FlxEase.backIn, onComplete: function() {
        yellow_walk.playAnim("fall");
        new FlxTimer().start(0.06, function(_) {
            yellow_walk.playAnim("die");
        });
    }});
}

function handleCheezit(){
    cheezit.playAnim("walk_one");
    FlxTween.tween(cheezit, {x : -1000}, 6, {onComplete: function(){
        cheezit.playAnim("open");
        cheezit.animation.finishCallback = function(a) {
            switch(a){
                case "open":
                    cheezit.playAnim("go_in");
                case "go_in":
                    cheezit.playAnim("clip");
                case "clip":
                    cheezit.playAnim("last_push");
                case "last_push":
                    cheezit.playAnim("hand_back");
                case "hand_back":
                    cheezit.playAnim("finger");
                case "finger":
                    cheezit.playAnim("spin_finger");
                case "spin_finger":
                    cheezit.playAnim("down");
                case "down":
                    cheezit.playAnim("walk_two");
                    cheezit.scale.x = -1;
                    FlxTween.tween(cheezit, {x: -1801}, 6);
            }
        };
    }});
}

var useCup:Bool = false;

function onDadHit(event) {
    if (!event.note.isSustainNote && useCup){
        FlxTween.cancelTweensOf(cup);
        if (event.direction == 0) {
            cup.alpha = 1;
            handleCup();
        }
        else{
            cup.alpha = 0;
        }
    }
}

function handleCup(){
    cup.x = dad.x + 350;
    cup.y = dad.y + 250;
    FlxTween.cancelTweensOf(cup);
    FlxTween.tween(cup, {y: cup.y-200}, 0.25, {ease: FlxEase.expoOut, onComplete: function(a){
        FlxTween.tween(cup, {y: cup.y+200}, 0.25, {ease: FlxEase.quartIn, onComplete: function(a){
            cup.alpha = 0;
        }});
    }});
}

function handleSmall() {
    smallbob.playAnim("walk");

    FlxTween.tween(smallbob, {x: -400}, 7, {
        onComplete: function(_) {
            smallbob.playAnim("nose");
        }
    });
}

function spawnNose(){
    nose.x = smallbob.x + 200;
    nose.y = smallbob.y;
    nose.alpha = 1;
    FlxTween.tween(nose, {x: nose.x + 1000}, 2);
    FlxTween.tween(nose, {y: nose.y - 1000}, 1.5, {ease:FlxEase.expoIn});
}

function handleHola() {
    holabob.playAnim("run");

    holabob.scale.x = 0.5;
    holabob.scale.y = 0.5;
    holabob.alpha = 0;

    FlxTween.tween(holabob, {alpha: 1}, 1);

    // Run forward and grow
    FlxTween.tween(holabob, {y: holabob.y + 140}, 3);

    FlxTween.tween(holabob.scale, {x: 1, y: 1}, 3, {
        onComplete: function(_) {
            // TRIP
            holabob.playAnim("trip");
            smallbob.playAnim("what");
            spawnNose();

            var startY:Float = holabob.y;
            var forwardDistance:Float = 180;
            var arcHeight:Float = 150;
            var jumpDuration:Float = 1;
            var elapsed:Float = 0;

            // Jump in an arc while continuing forward
            FlxTween.num(0, 1, jumpDuration, {
                ease: FlxEase.linear,
                onUpdate: function(tween) {
                    var t:Float = tween.value;

                    holabob.y = startY
                        + forwardDistance * t
                        - arcHeight * 4 * t * (1 - t);
                },
                onComplete: function(_) {

                    // SLIDE forward after landing
                    holabob.playAnim("fall");
                    smallbob.playAnim("sad");
                    FlxG.sound.play(Paths.sound("holabobtrip"), 1.25);
                    var slideStartY:Float = holabob.y;

                    FlxTween.tween(holabob, {
                        y: slideStartY + 500
                    }, 2, {
                        ease: FlxEase.quadOut
                    });

                    FlxTween.tween(holabob.scale, {
                        x: 1.5,
                        y: 1.5
                    }, 2, {
                        ease: FlxEase.quadOut,
                        onComplete: function(_) {
                            FlxTween.tween(holabob, {alpha: 0}, 0.5);
                        }
                    });
                }
            });
        }
    });
}

function handleGoat(){
    goat.alpha = 1;
    goat.playAnim("parry");
    goat.animation.finishCallback = function(a) {
        switch(a){
            case "parry":
                goat.playAnim("wave");
            case "wave":
                goat.playAnim("hide");
            case "hide":
                goat.alpha = 0;
        }
    };
}

function handleGun() {
    gun.alpha = 1;

    var startPosX:Float = boyfriend.x + 30;
    var startPosY:Float = boyfriend.y;

    var endPosX:Float = yellow_walk.x;
    var endPosY:Float = yellow_walk.y;

    var length:Float = 1;
    var arcHeight:Float = 300;

    gun.x = startPosX;
    gun.y = startPosY;

    var elapsed:Float = 0;

    FlxTween.num(0, 1, length, {
        onUpdate: function(tween) {
            var t:Float = tween.value;

            gun.x = startPosX + (endPosX - startPosX) * t;
            gun.y = startPosY + (endPosY - startPosY) * t
                - arcHeight * 4 * t * (1 - t);
        },
        onComplete: function(_) {
            gun.alpha = 0;
        }
    });

    FlxTween.tween(gun, {angle: 359}, length);
}


function handleCaptain() {
    var pos:Float = -500;

    captain.playAnim("run");

    FlxTween.tween(captain, {x: pos + 300}, 3, {
        onComplete: function turn(a) {
            captain.scale.x = -1;

            FlxTween.tween(captain, {x: pos - 300}, 1, {
                onComplete: function turnAgain(a) {
                    captain.scale.x = 1;

                    FlxTween.tween(captain, {x: pos - 100}, 0.4, {
                        onComplete: function brake(a) {
                            captain.playAnim("halt");

                            FlxTween.tween(captain, {x: pos}, 0.5, {
                                ease: FlxEase.quartOut,
                                onComplete: function(_) {
                                    handleCaptain2(pos);
                                }
                            });
                        }
                    });
                }
            });
        }
    });
}

function handleCaptain() {
    var pos:Float = 200;

    captain.playAnim("run");
    captain.scale.x = -1;

    FlxTween.tween(captain, {x: pos - 300}, 3, {
        onComplete: function turn(a) {
            captain.scale.x = 1;

            FlxTween.tween(captain, {x: pos + 300}, 1, {
                onComplete: function turnAgain(a) {
                    captain.scale.x = -1;

                    FlxTween.tween(captain, {x: pos + 100}, 0.4, {
                        onComplete: function brake(a) {
                            captain.playAnim("halt");

                            FlxTween.tween(captain, {x: pos}, 0.5, {
                                ease: FlxEase.quartOut,
                                onComplete: function(_) {
                                    handleCaptain2(pos);
                                }
                            });
                        }
                    });
                }
            });
        }
    });
}

function handleCaptain2(pos_:Float) {
    var pos:Float = pos_;

    captain.playAnim("stop", true);

    captain.animation.finishCallback = function(a) {
        switch (a) {
            case "stop":
                captain.playAnim("read", true);

                new FlxTimer().start(1, function(_) {
                    captain.playAnim("left_read", true);

                    new FlxTimer().start(1, function(_) {
                        captain.playAnim("read", true);

                        new FlxTimer().start(1, function(_) {
                            captain.playAnim("nod", true);

                            new FlxTimer().start(2, function(_) {
                                captain.playAnim("run", true);
                                captain.scale.x = -1;

                                FlxTween.tween(captain, {x: pos - 500}, 0.7, {
                                    onComplete: function(_) {
                                        captain.scale.x = 1;

                                        FlxTween.tween(captain, {x: 2000}, 4);
                                    }
                                });
                            });
                        });
                    });
                });
        }
    };
}

function handleKevinAndBlack(){
    kevin.playAnim("run", true);
    FlxTween.tween(kevin, {x: -kevin.x}, 5.5);
    black.playAnim("run");
    FlxTween.tween(black, {x: -kevin.x - (Math.abs(black.x - kevin.x))}, 5.5, {onComplete:function(_){
        FlxTween.tween(black, {x:-2000}, 7);
        black.playAnim("walk", true);
        kevin.playAnim("die", true);
        FlxG.sound.play(Paths.sound("kevindie"), 1);
        FlxTween.tween(kevin, {x: -300}, 2, {ease:FlxEase.quartOut, onComplete:function(_){
            FlxTween.tween(kevin, {alpha:0}, 1);
        }});
    }}); 
}

function handleGrannyAndFreddy(){
    granny.playAnim("drive", true);
    var grannyTime:Float = 10;
    var grannySpace:Float = Math.abs(2*granny.x);
    var grannyVel:Float = grannySpace / grannyTime;

    var freddyTime:Float = 1;

    FlxTween.tween(granny, {x: -granny.x}, grannyTime);

    new FlxTimer().start(7, function(_){
        freddy.playAnim("dash", true);
        FlxG.sound.play(Paths.sound("fazrun"), 1);
        FlxTween.tween(freddy,{x: granny.x - grannyVel * freddyTime},freddyTime, {onComplete:function dustin(_){
            freddy.playAnim("die", true);
            FlxG.sound.play(Paths.sound("fazstop"), 1);
            FlxTween.tween(freddy, {x: freddy.x + 100}, 0.75, {ease:FlxEase.quartOut});
            new FlxTimer().start(1, function(_){
                freddy.playAnim("dust", true);
            });
        }});
    });
}

var isRamActive:Bool = false;
function handleRamAndGoggles(){
    isRamActive = true;
    ram.scale.x = -1;
    ram.playAnim("run", true);

    FlxTween.tween(ram, {x: -ram.x * 1.5}, 10, {onComplete:function(_){
        isRamActive = false;
    }});
}

var gogglesVel:Float = 0;
var gogglesGravity:Float = 2500;
var gogglesRiseSpeed:Float = 1000;
var gogglesWasBelow:Bool = false;
var lastGogglesAnim:Int = 0;

function updateGoggles(delta:Float) {
    var targetY:Float = ram.y - 50;
    var isBelow:Bool = goggles.y > targetY;

    if (isBelow) {
        gogglesVel = -gogglesRiseSpeed;

        if (!gogglesWasBelow) {
            var randomNumber:Int;

            do {
                randomNumber = FlxG.random.int(1, 4);
            } while (randomNumber == lastGogglesAnim);

            lastGogglesAnim = randomNumber;
            goggles.playAnim(randomNumber + "die", true);
            FlxG.sound.play(Paths.sound("gogglehit" + randomNumber), 0.55);

        }
    } else {
        gogglesVel += gogglesGravity * delta;
    }

    gogglesWasBelow = isBelow;

    goggles.x = ram.x - ram.width / 2.5;
    goggles.y += gogglesVel * delta;
}


function handleTreeAndPurple() {
    purple.alpha = 1;
    purple.playAnim("idle", true);

    var targetY:Float = tree.y;

    FlxTween.tween(tree, {x: purple.x - 350}, 5, {
        onComplete: function(_) {
            tree.playAnim("wag", true);

            new FlxTimer().start(1.5, function(_) {
                tree.playAnim("blow", true);
                FlxTween.tween(tree, {y: tree.y - 50}, 0.5, {onComplete: function(_){
                    tree.y = targetY;
                    handleTreeDeath();
                }});
                tree.animation.finishCallback = function(a) {
                    if (a == "blow") {
                        tree.y = targetY;
                        
                    }
                };
            });
        }
    });
}

function handleTreeDeath() {
    purple.playAnim("freak", true);
    FlxG.sound.play(Paths.sound("popbubble"), 0.75);
    new FlxTimer().start(0.5, function(_) {
        var landingY:Float = purple.y;
        var jumpHeight:Float = 30 + purple.width / 2;
        purple.playAnim("run", true);
        FlxG.sound.play(Paths.sound("purplejump"), 0.75);
        FlxTween.tween(purple, {y: landingY - jumpHeight}, 0.25, {
            ease: FlxEase.quartOut,
            onComplete: function(_) {
                FlxTween.tween(purple, {y: landingY}, 0.25, {
                    ease: FlxEase.quartIn,
                    onComplete: function(_) {
                        FlxTween.tween(purple.scale, {x: -1}, 0.25);
                        var crushX:Float = tree.x;

                        FlxTween.tween(purple, {x: crushX}, 0.6, {
                            ease: FlxEase.backIn,
                            onComplete: function(_) {
                                tree.playAnim("die", true);
                                FlxG.sound.play(Paths.sound("treesplat"), 0.75);
                                FlxTween.tween(purple, {x: -2000}, 0.3, {ease: FlxEase.linear, onComplete:function(_){
                                    FlxG.sound.play(Paths.sound("shardpurple"), 0.75);
                                    spawnPurpleShards(purple.x + 200, purple.y);
                                }});  
                            }
                        });
                    }
                });
            }
        });
    });
}

var glassShardTextures:Array<String> = [
    "1",
    "2",
    "3",
    "4",
    "5",
    "6"
];

function spawnPurpleShards(x:Float, y:Float) {
    for (i in 0...14) {
        var texture:String = FlxG.random.getObject(glassShardTextures);
        var shard = new FlxSprite(x, y);

        shard.loadGraphic(Paths.image("stages/missclick/shards/purpleshard" + texture));
        shard.x -= shard.width / 2;
        shard.y -= shard.height / 2;
        shard.antialiasing = true;
        shard.cameras = [PlayState.instance.camGame];

        PlayState.instance.add(shard);

        // Mostly rightward, with randomized vertical launch velocity.
        var velocityX:Float = FlxG.random.float(550, 1650);
        var velocityY:Float = FlxG.random.float(-800, 150);
        var gravity:Float = FlxG.random.float(700, 2100);
        var spin:Float = FlxG.random.float(-600, 600);

        var elapsed:Float = 0;
        var lifetime:Float = FlxG.random.float(1.2, 2.0);

        // Update each shard's physics independently.
        var physicsTimer = new FlxTimer().start(1 / 60, function(_) {
            // Movement is handled below by the per-frame update.
        });

        FlxTween.num(0, lifetime, lifetime, {
            ease: FlxEase.linear,
            onUpdate: function(tween) {
                var newElapsed:Float = tween.percent * lifetime;
                var dt:Float = newElapsed - elapsed;
                elapsed = newElapsed;

                velocityY += gravity * dt;
                shard.x += velocityX * dt;
                shard.y += velocityY * dt;
                shard.angle += spin * dt;
            },
            onComplete: function(_) {
                PlayState.instance.remove(shard, true);
                shard.destroy();
            }
        });
    }
}

function triggerSabotage() {
    FlxTween.cancelTweensOf(sabotage);
    sabotage.alpha = 0.5;

    FlxTween.tween(sabotage, {alpha: 0}, 1.5, {
        ease: FlxEase.quartOut
    });
}

function handleJosuke() {
    josuke.playAnim("run", true);
    FlxTween.tween(josuke, {x: holabob.x}, 6, {onComplete: function(_){
        josuke.playAnim("idle");
    }});
}

function handleDemon() {
    josuke.playAnim("look", true);
    demon.scale.x = -1;

    FlxTween.tween(demon, {x: holabob.x}, 2, {ease:FlxEase.quartIn, onComplete: function(_){
        josuke.alpha = 0;
        FlxG.sound.play(Paths.sound("justhit"), 1);
        FlxTween.tween(demon, {x: -2000}, 2, {ease:FlxEase.backIn});
    }});
}