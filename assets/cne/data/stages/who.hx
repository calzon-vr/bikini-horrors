import flixel.effects.particles.FlxTypedEmitter;
import flixel.effects.particles.FlxEmitterMode;
import hxvlc.flixel.FlxVideoSprite;

final strum_tweens = true;
var zoomStuff:Bool = true;
var files:FlxTypedEmitter;
var blackSpr:FlxSprite;
var FINAL:FlxSprite;

var screen:FlxSprite;
var photo:FlxSprite;
var sick:FlxSprite;

var camFuck:FlxCamera;
var camFuck2:FlxCamera;

var vidPlaying:Bool=false;

function create()
{
    camFuck = new FlxCamera();
    camFuck.bgColor = 0; 
    FlxG.cameras.insert(camFuck, FlxG.cameras.list.indexOf(camHUD), false);
    camFuck2 = new FlxCamera();
    camFuck2.bgColor = 0; 
    FlxG.cameras.add(camFuck2, false);
    // FlxG.cameras.insert(camFuck2, FlxG.cameras.list.indexOf(camHUD), false);

    blackSpr = new FlxSprite().makeGraphic(1280 * 3, 720 * 3, FlxColor.BLACK);
    blackSpr.screenCenter();
    blackSpr.scrollFactor.set();
    blackSpr.camera = camFuck;
    add(blackSpr);

    photo = new FlxSprite();
    photo.frames = Paths.getSparrowAtlas('stages/who/phototottoto');
    photo.animation.addByPrefix("idle", 'photo', 24, true);
    photo.animation.play('idle', true);
    photo.camera = camFuck;
    photo.scale.set(0.75,0.75);
    photo.updateHitbox();
    photo.screenCenter();
    photo.alpha = 0.001;
    add(photo);

    sick = new FlxSprite();
    sick.frames = Paths.getSparrowAtlas('stages/who/imsick');
    sick.animation.addByPrefix("idle", 'imsick', 24, true);
    sick.animation.play('idle', true);
    sick.camera = camFuck;
    sick.scale.set(0.8, 0.8);
    sick.updateHitbox();
    sick.screenCenter();
    sick.alpha = 0.001;
    add(sick);

    screen = new FlxSprite();
    screen.loadGraphic(Paths.image('stages/who/screen2'));
    screen.loadGraphic(Paths.image('stages/who/screen1'));
    screen.camera = camHUD;
    screen.setGraphicSize(1280, 720);
    screen.updateHitbox();
    screen.screenCenter();
    screen.alpha = 0.0001;
    screen.camera = camFuck;
    add(screen);
    
    final H:Float = FlxG.height;
    final W:Float = FlxG.width;
    final count:Int = 190; // raise this if you can see gaps between folders
    final speed:Float = 1.4; // 1.0 = current speed

    files = new FlxTypedEmitter(0, 0);
    files.launchMode = FlxEmitterMode.SQUARE;
    files.velocity.set(-30, H * 1.3 * speed, 30, H * 1.9 * speed);
    files.angle.set(0, 360);
    files.angularVelocity.set(-90, 90);
    files.scale.set(0.4, 0.4, 0.5, 0.5, /****/ 0.4, 0.4, 0.5, 0.5);
    files.lifespan.set(3.5 / speed, 3.5 / speed);
    files.loadParticles(Paths.image('stages/who/folder'), count, 16, true);
    files.camera = camFuck;

    var p = files.members[0];
    var pad:Float = Math.max(p.frameWidth, p.frameHeight) + 50;

    files.x = 0;
    files.width = W;
    files.height = H * 2;
    files.y = -(H * 2) - pad;
    add(files);

    overlay = new FlxSprite().loadGraphic(Paths.image('stages/who/CAMERATHINGY'));
    overlay.screenCenter();
    overlay.scrollFactor.set();
    overlay.camera = camFuck2;
    add(overlay);

    FINAL = new FlxSprite().loadGraphic(Paths.image('stages/who/LASTWHOO'));
    FINAL.scale.set(0.75, 0.75);
    FINAL.updateHitbox();
    FINAL.screenCenter();
    FINAL.scrollFactor.set();
    FINAL.camera = camFuck2;
    FINAL.alpha = 0.001;
    add(FINAL);


    vig.blend = BlendMode.ADD;
    vig.color = FlxColor.RED;
    vig.camera = camFuck;
    vig.scale.set(0.5,0.5);
    vig.updateHitbox();
    vig.screenCenter();
    vig.alpha = 0.001;
    
    bg2.visible = false;
    papers.visible = false;
    cut.visible = false;
    kitchen1.visible = kitchen2.visible = false;
    table1.visible = table2.visible = hands.visible = false;
    carol.visible = aron.visible = gem.visible = false;

    wall.visible = grey.visible = false;

    dad.zoomFactor = 0.9125;
    dad.scrollFactor.set(1.175, 1.175);

}

function onSongStart()
{
    FlxTween.tween(blackSpr, {alpha: 0}, 1);
    FlxTimer.wait(0.3, ()->{
        PlayState.instance.inst.onComplete = play;
        trace(PlayState.instance.inst.onComplete);
        trace('HELKOELPLE[PDSAKKLSAJGFKJLEDS    ]');
    });
}

function play()
{
    if (vidPlaying)
        return;

    vidPlaying = true;

    canPause = false;
    vid = new FlxVideoSprite();
    //vid.autoVolumeHandle = false; 
    add(vid);

    vid.bitmap.onFormatSetup.add(function() {
        vid.setGraphicSize(FlxG.width, FlxG.height);
        vid.camera = camFuck2;
        vid.updateHitbox();
        vid.screenCenter();
    });

    if (vid.load(Paths.video("who/last", "mp4"))) {
        vid.bitmap.onEndReached.add(onFinish);
        vid.play();
    } else {
        onFinish();
    }
    // endSong();
}

function onFinish() {
    if (vid != null) {
        vid.stop();
        vid.destroy();
        remove(vid);
        vid = null;
        endSong();
    }
}


function onEvent(e)
{
    switch(e.event.name)
    {
        case 'WHO':
            switch(e.event.params[0])
            {
                case 'DIE':
                    FINAL.alpha = 1;
                    camFuck2.bgColor = FlxColor.BLACK;

                    FlxTimer.wait(1.4, ()->{
                        FlxTween.tween(FINAL, {alpha: 0}, 2);
                    });
                case 'fade':
                    FlxTween.cancelTweensOf(vig);
                    FlxTween.tween(vig, {alpha: 0}, 2);


                    FlxTween.cancelTweensOf(camHUD);
                    FlxTween.tween(camHUD, {alpha: 0}, 2);
                    FlxTween.tween(blackSpr, {alpha: 1}, 1);

                case 'fade2':
                    FlxTween.tween(blackSpr, {alpha: 1}, 1);

                case 'flash':
                    blackSpr.alpha = 0;
                    FlxG.camera.flash(FlxColor.BLACK, 2);
                    FlxG.camera.visible = true;

                    FlxTween.tween(camHUD, {alpha: 1}, 2, {startDelay: 0.5});
                    if(PlayState.instance.curStep < 2700)
                    defaultCamZoom = 0.55;
                case 'photo':
                    final time = 27;

                    camGame.flash(FlxColor.WHITE, 2);
                    screen.alpha = 0.0;
                    blackSpr.alpha = 0.2;
                    camFuck.zoom = 0.5;
                    photo.angle = -4;

                    FlxTween.tween(blackSpr, {alpha: 0.85}, time*0.8);
                    FlxTween.tween(camFuck, {zoom: 1}, time, {ease: FlxEase.quadOut});
                    FlxTween.tween(photo, {alpha: 1}, time/8, {ease: FlxEase.quadOut});
                    FlxTween.tween(photo, {angle: 4}, time, {ease: FlxEase.quadOut});
                case 'sick':
                    FlxTween.cancelTweensOf(camFuck);
                    FlxTween.cancelTweensOf(blackSpr);
                    camFuck.zoom = 1;

                    FlxTween.tween(photo, {alpha: 0}, 2, {ease: FlxEase.quadOut});
                    FlxTween.tween(sick, {alpha: 1}, 1, {ease: FlxEase.quadOut});
                    FlxTween.tween(camFuck, {zoom: 0.8}, 4, {ease: FlxEase.quintOut});

                    FlxTween.tween(blackSpr, {alpha: 1.0}, 3);

                    for(i in [healthBarBG, healthBar, iconP1, iconP2])
                        FlxTween.tween(i, {alpha: 0}, 4);
                    
                case 'screen':
                    screen.alpha = 1;
                    screen.loadGraphic(Paths.image('stages/who/screen' + e.event.params[1]));   

                case 'files':
                    files.start(true, 0, 0);

                case 'paperbg':
                    papers.visible = true;
                    defaultCamZoom = 0.5;

                    dad.setPosition(800, 600);
                    boyfriend.setPosition(1990, 650);

                    for (i in 0...4) {
                        if(!strum_tweens) continue;
                        var strum = PlayState.instance.playerStrums.members[i];
                        // FlxTween.cancelTweensOf(strum);
                        FlxTween.tween((strum), {x: (strum.x + (FlxG.width / 4))}, 1, {ease:FlxEase.quadInOut});
                    }

                case 'return to 2':
                    for (i in 0...4) {
                        if(!strum_tweens) continue;
                        var strum = PlayState.instance.playerStrums.members[i];
                        // FlxTween.cancelTweensOf(strum);
                        FlxTween.tween((strum), {x: (strum.x - (FlxG.width / 4))}, 1, {ease:FlxEase.quadInOut});
                    }
                    papers.visible = false;
                    
                    dad.setPosition(1090, 850);
                    boyfriend.setPosition(630, 690);

                    FlxTween.tween(vig, {alpha: 1}, 1.5, {type: 4});

                case 'ugt1':
                    cut.visible = true;

                    dad.setPosition(1150, 500);
                    boyfriend.setPosition(500, 430);
                    for (i in 0...4) {
                        if(!strum_tweens) continue;
                        var strum = PlayState.instance.playerStrums.members[i];
                        // FlxTween.cancelTweensOf(strum);
                        FlxTween.tween((strum), {x: (strum.x + (FlxG.width / 4))}, 1, {ease:FlxEase.quadInOut});
                    }
                case 'pov':
                    switch(e.event.params[1])
                    {
                        case 'ugt':
                            camGame.flash(FlxColor.BLACK, 0.7);

                            for(i in [dad, kitchen1, table1, aron, hands])
                                i.visible = false;
                            for(i in [boyfriend, kitchen2, table2, carol, gem])
                                i.visible = true;

                        case 'mata':
                            camGame.flash(FlxColor.BLACK, 0.7);

                            for(i in [dad, kitchen1, table1, aron, hands])
                                i.visible = true;
                            for(i in [boyfriend, kitchen2, table2, carol, gem])
                                i.visible = false;

                        default:
                            for(i in [camFuck, photo, sick, blackSpr])
                                FlxTween.cancelTweensOf(i);
                            photo.alpha = sick.alpha = blackSpr.alpha = 0;
            
                            defaultCamZoom = 0.325;
                            kitchen1.visible = table1.visible = true;
                            kitchen2.visible = table2.visible = false;

                            // dad.setPosition(550, 750);

                    }
                case 'final':
                    for(i in [healthBarBG, healthBar, iconP1, iconP2])
                        FlxTween.tween(i, {alpha: 0}, 4);


                    wall.visible = grey.visible = dad.visible = true;
                    table1.visible = table2.visible = hands.visible = false;
                    defaultCamZoom = 0.4;

            }
        case 'VideoSprite':
            switch(e.event.params[0])
            {
                case 'who/everyone loves cameras':
                    FlxTween.cancelTweensOf(camHUD);
                    camHUD.alpha = 1;
                case 'who/die':
                    blackSpr.alpha = 1;
                    sick.alpha = photo.alpha = 0.0;

                    FlxTween.tween(camHUD,{alpha:0},1,{startDelay:3});
                case 'who/trans':
                    FlxTween.tween(camHUD, {alpha: 0}, 0.4);
                    FlxG.camera.visible = false;

                    zoomStuff = gradient.visible = false;
                    defaultCamZoom = 0.8;

                    bg2.visible = true;

                    dad.setPosition(1090, 850);
                    boyfriend.setPosition(630, 690);
            }
    }
}

function onCameraMove(e) {
    if(!zoomStuff) return;

    switch (curCameraTarget) {
        case 0: defaultCamZoom = 0.5;
        case 1: defaultCamZoom = 0.67;
    }
}