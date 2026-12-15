// Script by Chezzar
import funkin.backend.MusicBeatState;
import funkin.menus.credits.CreditsMain;
import funkin.options.OptionsMenu;
import funkin.editors.EditorPicker;
import funkin.menus.ModSwitchMenu;
import funkin.savedata.FunkinSave;
import funkin.savedata.HighscoreEntry;
import lime.system.System;

import haxe.Json;
import flixel.text.FlxText.FlxTextAlign;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxCamera;
import flixel.text.FlxTextBorderStyle;
import lime.app.Application;

import funkin.backend.utils.DiscordUtil;


import Date;

import SaveChecker;

var selectedColor = 0x7A1A26;

var water:CustomShader = null;
var water2:CustomShader = null;
var bgCam:FlxCamera = new FlxCamera();
var gameCam:FlxCamera = new FlxCamera();
var transitioning:Bool = false;
var logo:FlxSprite;

// Sea / Background animation variables
var menuSeaLayers:Array = [];
var menuSeaSpeed:Float = -400;
var menuSeaActive:Bool = false;
var menuFondo:FlxSprite;
var menuSun:FlxSprite;
var menuCloudLayers:Array = [];

var menuActive:Bool = false;
var menuItems:Array = [];
var selectedIndex:Int = 0;
var itemLabels:Array<String> = ["Free Pay", "DLCs", "Optiones", "Credits"];
var menuInputDelay:Float = 0;
var textWidth;
var shadow = new FlxSprite();
var warn:FlxText;

var shake_time:Float = 0;
var shake_duration:Float = 0;
var shake_power:Float = 0;

var shakeSeedX:Float = FlxG.random.float(0, 9999);
var shakeSeedY:Float = FlxG.random.float(0, 9999);

var selecPrisonMusic = null;
var loop_prison_hit;
var storyEventFound:Bool = false;

function createMenuBackground(prefix:String)
{
    menuFondo = new FlxSprite();
    menuFondo.loadGraphic(Paths.image("stages/island/" + prefix + "fondo"));
    menuFondo.scale.set(0.5, 0.5);
    menuFondo.updateHitbox();
    menuFondo.camera = bgCam;

    menuFondo.x = (FlxG.width - menuFondo.width) / 2;
    menuFondo.y = (FlxG.height - menuFondo.height) / 2;

    add(menuFondo);

    if (prefix == "atardecer/")
    {
        menuSun = new FlxSprite();
        menuSun.loadGraphic(Paths.image("stages/island/atardecer/sol"));
        menuSun.scale.set(0.25, 0.25);
        menuSun.updateHitbox();
        menuSun.camera = bgCam;

        menuSun.x = (FlxG.width - menuSun.width) / 2 + 150;
        menuSun.y = (FlxG.height - menuSun.height) / 2 - 200;

        add(menuSun);
    }
}

function createMenuClouds(prefix:String)
{
    menuCloudLayers = [];
    var clouds;

    clouds = [
        {name: prefix + "nubes_1", y: 40, scroll: 0.05},
        {name: prefix + "nubes_2", y: 140, scroll: 0.2}
    ];

    for (cloudData in clouds)
    {
        var sprites = [];
        for (i in 0...3)
        {
            var spr = new FlxSprite();
            spr.loadGraphic(Paths.image("stages/island/" + cloudData.name));
            spr.scale.set(0.5, 0.5);
            spr.updateHitbox();
            spr.camera = bgCam;

            spr.x = i * spr.width;
            spr.y = cloudData.y;

            sprites.push(spr);
            add(spr);
        }

        menuCloudLayers.push({
            sprites: sprites,
            width: sprites[0].width,
            speedFactor: cloudData.scroll
        });
    }
}

function createMenuSea(prefix:String)
{
    menuSeaLayers = [];
    var layers = [
        {name: prefix + "mar_atras", speedFactor: 0.2},
        {name: prefix + "no_tan_atras", speedFactor: 0.4},
        {name: prefix + "no_tan_alante", speedFactor: 0.7},
        {name: prefix + "mar_alante", speedFactor: 1.0}
    ];

    for (layerData in layers)
    {
        var sprites = [];
        for (i in 0...3)
        {
            var spr = new FlxSprite();
            spr.loadGraphic(Paths.image("stages/island/" + layerData.name));
            spr.scale.set(0.5, 0.5);
            spr.updateHitbox();
            spr.camera = bgCam;

            spr.x = i * spr.width;
            spr.y = FlxG.height * 0.9 - spr.height / 2;

            sprites.push(spr);
            add(spr);
        }

        menuSeaLayers.push({
            sprites: sprites,
            width: sprites[0].width,
            speedFactor: layerData.speedFactor
        });
    }

    menuSeaActive = true;
}

function create() {
    trace("Save name: " + FlxG.save.name);
    trace("Save path: " + FlxG.save.path);
    trace("Is bound: " + FlxG.save.isBound);

    trace(FlxG.save.data.clearedSongs);

    checkStoryProgression();
    SaveChecker.validate();

    menuActive = false;
    transitioning = false;

    var targetSong:String = "freakyMenu";
    if (FlxG.save.data.hasFinishedStory){
        targetSong = "new_menu";
        selectedColor = FlxColor.fromRGB(200,0,200);
    }

    if (FlxG.sound.music == null || FlxG.sound.music.assetPath != Paths.music(targetSong)) {
        FlxG.sound.playMusic(Paths.music(targetSong), 1.0, true);
    }

    bgCam.bgColor = 0x00000000;
    gameCam.bgColor = 0x00000000;
    bgCam.useBgAlphaBlending = true;
    gameCam.useBgAlphaBlending = true;

    if (Options.gameplayShaders && !FlxG.save.data.hasFinishedStory) {
        water = new CustomShader("waterDistortion");
        water.strength = 0.5;
        bgCam.addShader(water);

        water2 = new CustomShader("waterDistortion");
        water2.strength = 0.1;
        gameCam.addShader(water2);
    }

    FlxG.cameras.add(bgCam, false);
    FlxG.cameras.add(gameCam, false);

    var bgArt = new FlxSprite();
    bgArt.loadGraphic(Paths.image('title-bg'));
    bgArt.scale.set(0.65, 0.65);
    bgArt.alpha = 0;
    bgArt.updateHitbox();
    bgArt.camera = bgCam;
    add(bgArt);

    if (FlxG.save.data.hasFinishedStory == true)
    {
        bgArt.visible = false;

        var time = getTime();

        createMenuBackground(time);
        createMenuSea(time);
        createMenuClouds(time);
    }
    else
    {
        FlxTween.tween(bgArt, {alpha: 0.7}, 6.2, {ease: FlxEase.quartOut});
    }

    var vignette = new FlxSprite();
    vignette.loadGraphic(Paths.image('vignette'));
    vignette.scale.set(1, 1);
    vignette.updateHitbox();
    vignette.camera = gameCam;
    add(vignette);

    if (FlxG.save.data.hasFinishedStory)
        vignette.alpha = 0.75;

    shadow = new FlxSprite();
    if (FlxG.save.data.hasFinishedStory)
        shadow.loadGraphic(Paths.image('menus/titlescreen/terror_y_diversion'));
    else
        shadow.loadGraphic(Paths.image('menus/titlescreen/SPONGEFUNESLOGO'));
    shadow.scale.set(0.5, 0.5);
    shadow.updateHitbox();
    shadow.color = 0xFF000000; // black
    shadow.alpha = 0.5;
    shadow.x = (FlxG.width - shadow.width) / 2 + 14;
    shadow.y = -shadow.height + 14;
    shadow.camera = gameCam;
    add(shadow);

    FlxTween.tween(shadow, {y: (FlxG.height - shadow.height) / 2 + 14}, 4.2, {
        ease: FlxEase.quartOut,
        onComplete: (_) -> {
            FlxTween.tween(shadow, {y: shadow.y - 15}, 1.4, {
                type: FlxTween.PINGPONG,
                ease: FlxEase.sineInOut
            });
        }
    });

    logo = new FlxSprite();
    if (FlxG.save.data.hasFinishedStory)
        logo.loadGraphic(Paths.image('menus/titlescreen/terror_y_diversion'));
    else
        logo.loadGraphic(Paths.image('menus/titlescreen/SPONGEFUNESLOGO'));
    logo.scale.set(0.5, 0.5);
    logo.updateHitbox();
    logo.x = (FlxG.width - logo.width) / 2;
    logo.y = -logo.height;
    logo.camera = gameCam;
    add(logo);

    FlxTween.tween(logo, {y: (FlxG.height - logo.height) / 2}, 4.2, {
        ease: FlxEase.quartOut,
        onComplete: (_) -> {
            FlxTween.tween(logo, {y: logo.y - 15}, 1.4, {
                type: FlxTween.PINGPONG,
                ease: FlxEase.sineInOut
            });
        }
    });

    jailSprite = new FunkinSprite(650, 85, Paths.image("menus/prison/horror_bob_jail"));
    jailSprite.camera = gameCam;
    jailSprite.scale.set(0.5,0.5);
    jailSprite.x = 1260 - jailSprite.width/2 - 150 * jailSprite.scale.x;
    jailSprite.y = FlxG.height - jailSprite.height/2 - 150 * jailSprite.scale.y;
    
    add(jailSprite);
    jailSprite.visible = false;
    jailSprite.animation.addByPrefix("horror_jail", "horror_jail", 24, true);
    jailSprite.animation.addByPrefix("sound", "sound", 24, false);
    jailSprite.addOffset("sound", 36, 15);

    if (FlxG.save.data.unlockedV2){
        jailSprite.alpha = 0;
    }

    jailSprite.playAnim("horror_jail");

    warn = new FlxText(0, 0, FlxG.width, "Press enter to play me game", 25);

    if (FlxG.save.data.hasFinishedStory)
        warn.text = "WELCOMER BACK!!!";

    warn.setFormat(
        Paths.font("KrabbyPatty.otf"),
        25,
        0xFFFFFFFF,
        FlxTextAlign.CENTER,
        FlxTextBorderStyle.SHADOW,
        0xFF000000
    );

    warn.borderSize = 2;
    warn.screenCenter();
    warn.antialiasing = true;
    warn.y += 300;
    warn.camera = gameCam;
    add(warn);
    
    var baseY = warn.y;
    FlxTween.num(0, 1, 2, { type: FlxTween.PINGPONG, ease: FlxEase.sineInOut }, (val:Float) -> {
        warn.y = baseY - 10 + (val * 20);
    });

    for (i in 0...itemLabels.length) {
        textWidth = 400;
        var item = new FlxText(0, 230 + i * 70, textWidth, itemLabels[i], 85);
        item.setFormat(Paths.font("KrabbyPatty.otf"), 32, 0xFFFFFF, FlxTextAlign.RIGHT, 0x000000);
        item.antialiasing = true;
        item.borderSize = 2;
        item.borderColor = 0xFF170E41;
        item.borderStyle = FlxTextBorderStyle.OUTLINE;
        item.visible = false;
        item.camera = gameCam;

        item.x = FlxG.width / 2 + 120 - textWidth;

        add(item);
        menuItems.push(item);
    }
    menuItems.push(jailSprite);
    if (FlxG.save.data.unlockedV2){
        menuItems.remove(jailSprite);
    }

    storyEventFound = FlxG.save.data.storyStage > FlxG.save.data.lastSeenStage || !FlxG.save.data.hasMetPrisoner;
    if (storyEventFound){
        playPrisonHitLoop();
    }
}

var tottalTimer:Float = FlxG.random.float(100, 1000);

function update(elapsed:Float) {
    if (menuSeaActive)
    {
        for (layer in menuSeaLayers)
            moveMenuSeaLayer(layer, elapsed);
        for (layer in menuCloudLayers)
            moveMenuCloudLayer(layer, elapsed);
    }

    if (shake_time > 0)
    {
        shake_time -= elapsed;

        var strength = shake_power * (shake_time / shake_duration);
        var t = tottalTimer * 35;

        var offsetX = Math.sin(t + shakeSeedX) * strength * FlxG.width;
        var offsetY = Math.cos(t + shakeSeedY) * strength * FlxG.height;

        gameCam.x = offsetX;
        gameCam.y = offsetY;
        bgCam.x = offsetX;
        bgCam.y = offsetY;

        if (shake_time <= 0)
        {
            gameCam.x = 0;
            gameCam.y = 0;
            bgCam.x = 0;
            bgCam.y = 0;
        }
    }

    water?.time = (tottalTimer += elapsed);
    water2?.time = (tottalTimer += elapsed);

    if (FlxG.keys.justPressed.SEVEN) {
        persistentUpdate = false;
        persistentDraw = true;
        openSubState(new EditorPicker());
    }

    var upP = controls.UP_P;
    var downP = controls.DOWN_P;
    var scroll = FlxG.mouse.wheel;

    if (controls.SWITCHMOD) {
        openSubState(new ModSwitchMenu());
        persistentUpdate = false;
        persistentDraw = true;
    }

    if (menuInputDelay > 0) {
        menuInputDelay -= elapsed;
        if (menuInputDelay <= 0) menuInputDelay = 0;
    }

    if (controls.ACCEPT && !menuActive && !transitioning) {
        FlxG.sound.play(Paths.sound('menu/scroll'));
        menuActive = true;
        menuInputDelay = 0.4;
        startMenuTransition();
    }

    if (menuActive && !transitioning && menuInputDelay <= 0) {
        if (controls.UP_P) {
            FlxG.sound.play(Paths.sound('menu/scroll'));
            selectedIndex = (selectedIndex - 1 + menuItems.length) % menuItems.length;
            updateMenuVisuals();
        }
        if (controls.DOWN_P) {
            FlxG.sound.play(Paths.sound('menu/scroll'));
            selectedIndex = (selectedIndex + 1) % menuItems.length;
            updateMenuVisuals();
        }

        if (controls.ACCEPT) {
            if (selectedIndex != 3){
                transitioning = true;
                startPixelTransition(selectedIndex);
            }
            else
                System.openURL("https://bikinihorrors.neocities.org/credits");
            FlxG.sound.play(Paths.sound('menu/confirm'));
            
        }
    }
}

function moveMenuSeaLayer(layer, elapsed) {
    var w = layer.width;
    var n = layer.sprites.length;
    var speed = menuSeaSpeed * layer.speedFactor;

    for (spr in layer.sprites)
        spr.x += speed * elapsed;

    for (i in 0...n) {
        var spr = layer.sprites[i];

        if (speed < 0) {
            if (spr.x + w < 0)
                spr.x += w * n;
        }
        else {
            if (spr.x > FlxG.width)
                spr.x -= w * n;
        }
    }
}

function moveMenuCloudLayer(layer, elapsed)
{
    var w = layer.width;
    var n = layer.sprites.length;
    var speed = menuSeaSpeed * layer.speedFactor;

    for (spr in layer.sprites)
        spr.x += speed * elapsed;

    for (i in 0...n)
    {
        var spr = layer.sprites[i];

        if (speed < 0)
        {
            if (spr.x + w < 0)
                spr.x += w * n;
        }
        else
        {
            if (spr.x > FlxG.width)
                spr.x -= w * n;
        }
    }
}

var fade = new FlxSprite(0, 0);
function startPixelTransition(index:Int) {
    fade.makeGraphic(FlxG.width, FlxG.height, 0xFF000000);
    fade.alpha = 0;
    fade.scrollFactor.set();
    fade.camera = gameCam;
    trace(index);
    if (index == 1){
        handleShopEnter();
    }
    else{
        add(fade);
        FlxTween.tween(fade, {alpha: 1}, 1.5, {
            ease: FlxEase.quadInOut,
            onComplete: (_) -> {
                switch (index) {
                    case 0: FlxG.switchState(new ModState("VSelectionState"));
                    case 1: FlxG.switchState(new ModState("ShopState"));
                    case 2: FlxG.switchState(new OptionsMenu());
                    case 4: FlxG.switchState(new ModState("PrisonState"));
                }
            }
        });
    }
}

var furgo:FunkinSprite;

function handleShopEnter() {
    furgo = new FunkinSprite(
        FlxG.width,
        FlxG.height,
        Paths.image("menus/camioneta")
    );

    furgo.scale.set(0.5, 0.5);
    furgo.updateHitbox();
    furgo.addAnim("idle", "motorola", 20, true);
    furgo.playAnim("idle");
    furgo.camera = gameCam;

    furgo.y -= furgo.height;
    add(furgo);
    add(fade);

    furgo.alpha = 1;

    var duration:Float = 1.5;

    for (item in menuItems) {
        FlxTween.tween(item, {alpha: 0}, duration);
    }

    FlxTween.tween(logo, {alpha: 0}, duration);
    FlxTween.tween(shadow, {alpha: 0}, duration);
    FlxTween.tween(FlxG.sound.music, {volume:0}, 5);

    new FlxTimer().start(0.5, function(_) {
        FlxTween.tween(furgo, {x: 510}, 1.75, {
            ease: FlxEase.quartOut
        });

        new FlxTimer().start(1.5, function(_) {
            furgo.stopAnim();

            FlxG.sound.play(Paths.sound('una_cucaracha'), 0.75, false);

            FlxTween.tween(gameCam, {zoom: 3}, 2, {
                ease: FlxEase.quartInOut
            });

            FlxTween.tween(
                gameCam.scroll,
                {y: furgo.y - furgo.height - 60},
                2,
                {ease: FlxEase.quartInOut}
            );
            
            FlxTween.tween(fade, {alpha: 1}, 2, {
                ease: FlxEase.quartIn,
                onComplete: function(_) {
                    FlxG.switchState(new ModState("ShopState"));
                }
            });
        });
    });
}

function playPrisonHitLoop() {
    jailSprite.playAnim("sound", false);
    startShake(0.005, 0.1);
    loop_prison_hit = FlxG.sound.play(
        Paths.sound('prison-hit'),
        1.0,
        false,
        null,
        true,
        () -> {
            playPrisonHitLoop();
        }
    );
}

function startMenuTransition() {
    var targetLogoX = logo.x - 120;
    FlxTween.tween(logo, {x: targetLogoX}, 1.2, {
        ease: FlxEase.quartInOut
    });

    FlxTween.tween(shadow, {x: targetLogoX + 14}, 1.2, {
        ease: FlxEase.quartInOut
    });

    FlxTween.tween(warn, {alpha: 0}, 0.6, {ease: FlxEase.quartInOut});

    if (loop_prison_hit != null)
        FlxTween.tween(loop_prison_hit, {volume:1.0}, 0.6);

    for (i in 0...menuItems.length) {
        var item = menuItems[i];

        if (Std.isOfType(item, FlxText)) {
            item.visible = true;
            item.alpha = 0;
            item.x = FlxG.width + 100;

            FlxTween.tween(item, {
                x: FlxG.width - 60 - textWidth,
                alpha: 1
            }, 1.0 + i * 0.05, {
                ease: FlxEase.quartOut,
                onComplete: (_) -> updateMenuVisuals()
            });
        }
        else {
            item.visible = true;
            item.alpha = 0;

            FlxTween.tween(item, {alpha: 1}, 1, {
                ease: FlxEase.quartOut
            });
        }
    }
}

function updateMenuVisuals() {
    for (i in 0...menuItems.length) {
        var item = menuItems[i];
        var isSelected = (i == selectedIndex);

        FlxTween.cancelTweensOf(item);
        
        if (item == jailSprite){
            if (selecPrisonMusic != null){FlxTween.cancelTweensOf(selecPrisonMusic);}
            
            FlxTween.cancelTweensOf(FlxG.sound.music);
            FlxTween.cancelTweensOf(item.scale);
            FlxTween.tween(item.scale, {x: isSelected ? 0.57 : 0.5, y: isSelected ? 0.57 : 0.5}, 0.5, {ease: FlxEase.elasticOut});
            if (isSelected){
                jailSprite.playAnim("sound", false);
                startShake(0.01, 0.13);
                FlxG.sound.play(Paths.sound('prison-hit'), 1.0, false);
                FlxTween.tween(FlxG.sound.music, {volume:0.05}, 0.1);
                if (selecPrisonMusic == null){
                    selecPrisonMusic = FlxG.sound.play(Paths.music('prison_select'), 0.5, true);
                }
                else{
                    FlxTween.tween(selecPrisonMusic, {volume:0.5}, 0.4);
                }   
            }
            else{
                if (!storyEventFound){
                    jailSprite.playAnim("horror_jail", false);
                }
                FlxTween.tween(FlxG.sound.music, {volume:1}, 0.4);
                if (selecPrisonMusic != null){
                    FlxTween.tween(selecPrisonMusic, {volume:0}, 0.4);
                }
            }
        }
        else{
            FlxTween.tween(item.scale, {x: isSelected ? 1.3 : 1.0, y: isSelected ? 1.3 : 1.0}, 0.25, {ease: FlxEase.quartOut});
            item.color = isSelected ? selectedColor : 0xFFFFFFFF;
            item.borderColor = 0xFF170E41;

            FlxTween.tween(item, {
                x: (FlxG.width - 60 - item.width) + (isSelected ? -60 : 0)
            }, 0.25, {ease: FlxEase.quartOut});
        }
    }
}

function startShake(power:Float, duration:Float)
{
    shake_power = power;
    shake_duration = duration;
    shake_time = duration;
}

function getTime():String {
    var now = Date.now();
    var hours = now.getHours();

    if (hours >= 9 && hours < 18)
        return "";
    else if (hours >= 18 && hours < 21 || hours >= 5 && hours < 9)
        return "atardecer/";
    else
        return "noche/";
}