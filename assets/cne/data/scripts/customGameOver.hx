import hxvlc.flixel.FlxVideoSprite;
import funkin.game.PlayState;

var vid:FlxVideoSprite;
var isCustom:Bool = false;
var exiting:Bool = false;
var cam;

// Fortnite stuff
var jumpBg:FlxSprite;
var jumpSprite:FunkinSprite;
var jumpVoiceSound:FlxSound;
var isJumpscareActive:Bool = false;

function create(event) {
    var meta = PlayState.SONG.meta;

    if (meta != null && meta.customGameOver != null) {
        if (meta.customGameOver == "fortnite") {
            triggerFortnite();
            isCustom = true;
            event.cancel();
            return;
        }
        
        isCustom = true;
        event.cancel();
        startVideo(meta.customGameOver);
    }
}

function triggerFortnite() {
    if (isJumpscareActive) return;
    isJumpscareActive = true;

    cam = FlxG.cameras.list[FlxG.cameras.list.length - 1];

    jumpBg = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
    jumpBg.scrollFactor.set(0, 0);
    jumpBg.cameras = [cam];
    add(jumpBg);

    jumpSprite = new FunkinSprite();
    jumpSprite.frames = Paths.getSparrowAtlas('fortnite/jumpscare');
    jumpSprite.animation.addByPrefix('jump', 'jumpscare', 24, false);
    jumpSprite.screenCenter();
    jumpSprite.scrollFactor.set(0, 0);
    jumpSprite.cameras = [cam];
    add(jumpSprite);

    jumpSprite.animation.play('jump', true);
    FlxG.sound.play(Paths.sound('fortnite/jumpscare'));

    jumpSprite.animation.finishCallback = function(name:String) {
        if (name == 'jump') {
            jumpSprite.alpha = 0;
            playJumpscareVoiceline();
        }
    };
}

function playJumpscareVoiceline() {
    var randomNum:Int = FlxG.random.int(1, 3); 
    jumpVoiceSound = FlxG.sound.play(Paths.sound('fortnite/v_' + randomNum));

    if (jumpVoiceSound != null) {
        jumpVoiceSound.onComplete = function() {
            trace("¡La voiceline ha terminado, reiniciando canción!");
            retrySong();
        };
    } else {
        retrySong();
    }
}

function startVideo(name:String) {
    cam = FlxG.cameras.list[FlxG.cameras.list.length - 1];
    vid = new FlxVideoSprite();
    vid.scrollFactor.set(0, 0);
    vid.cameras = [cam];
    add(vid);

    vid.bitmap.onFormatSetup.add(function() {
        vid.setGraphicSize(FlxG.width, FlxG.height);
        vid.updateHitbox();
        vid.setPosition(0, 0);
        vid.width = FlxG.width;
        vid.height = FlxG.height;
        vid.scrollFactor.set(0, 0);
    });

    if (vid.load(Paths.video(name, "mp4"))) {
        vid.bitmap.onEndReached.add(function() {
            retrySong();
        });
        vid.play();
    } else {
        retrySong();
    }
}

function update(elapsed:Float) {
    if (!isCustom || exiting) return;

    if (FlxG.keys.justPressed.ENTER) {
        exiting = true;
        retrySong();
    }

    if (FlxG.keys.justPressed.ESCAPE) {
        exiting = true;
        exitToFreeplay();
    }
}

function cleanupVideo() {
    if (vid != null) {
        vid.stop();
        vid.destroy();
        remove(vid);
        vid = null;
    }
}

function retrySong() {
    if (cam != null) {
        cam.fade(FlxColor.BLACK, 0.5, false, function() {
            cleanupVideo();
            PlayState.loadSong(PlayState.instance.curSong, PlayState.difficulty);
            FlxG.switchState(new PlayState());
        });
    } else {
        PlayState.loadSong(PlayState.instance.curSong, PlayState.difficulty);
        FlxG.switchState(new PlayState());
    }
}

function exitToFreeplay() {
    if (cam != null) {
        cam.fade(FlxColor.BLACK, 0.5, false, function() {
            cleanupVideo();
            FlxG.switchState(new ModState("VersionHandler"));
        });
    } else {
        FlxG.switchState(new ModState("VersionHandler"));
    }
}