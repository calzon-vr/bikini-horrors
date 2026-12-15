
// Those Who Shop
import funkin.menus.FreeplayState.FreeplaySonglist;
import funkin.backend.assets.ModsFolder;
import BaseFreeplay;
import PackManager;
import BundleLoader;
import ShopkeeperManager;

var dialogueScript = importScript("data/scripts/DialogueManager");
var shopkeeperManager:ShopkeeperManager;

var baseFree:BaseFreeplay;
var behaviours:Map<String, Dynamic> = [];
var bundles:Map<String, Dynamic> = [];
var currentBundle:String = null;

var bundleSprites:Map<String, FlxSprite> = [];
var bundleShadows:Map<String, FlxSprite> = [];

var bgSprite:FlxSprite;
var frontSprite:FlxSprite;

var dialogue:Dynamic;
var pendingSong:String = null;
var enteringSong:Bool = false;
var dialogueActive:Bool = false;
var replayingDialogue:Bool = false;

var previousSelected:Int = -1;
var vroomSound;
var carSound;

// Dialogue rewatch button
var rewatchButton:FunkinSprite;
var rewatchButtonShown:Bool = false;
var rewatchButtonHovered:Bool = false;
var rewatchFadeTween:FlxTween;
var rewatchHoverTween:FlxTween;

var moneyText:FlxText = new FlxText(0, 0, 0, "", 32);

function toSongId(name:String):String {
    return name.toLowerCase().split(" ").join("-");
}

function startShopIntro() {
    FlxG.save.data.hasEnteredShop = true;

    FlxG.save.flush();

    moneyText.setFormat(Paths.font("KrabbyPatty.otf"), 52, FlxColor.YELLOW);
    moneyText.text = "9934019099134$";
    moneyText.alpha = 0;
    moneyText.antialiasing = true;
    moneyText.x = FlxG.width;
    add(moneyText);
    if (shopkeeperManager.activeShopkeeper == null) return;

    createDialogue(shopkeeperManager.activeShopkeeper, moneyText);

    if (dialogue == null) return;

    dialogue.finished = false;

    pendingSong = null;
    enteringSong = false;
    replayingDialogue = true;
    dialogueActive = true;

    baseFree.moveFreeze = true;
    baseFree.selectFreeze = true;

    try {
        dialogue.yap(dialogue, "intro");
    } catch (e:Dynamic) {
        trace("Shop intro failed: " + e);
        recoverShopDialogue();
        return;
    }
}

function postCreate() {
    FlxG.save.data.selectedVersion = 3;

    baseFree = new BaseFreeplay(this, 4);
    shopkeeperManager = new ShopkeeperManager();

    var modPath = ModsFolder.modsPath + ModsFolder.currentModFolder;
    bundles = BundleLoader.loadBundles(modPath, FlxG.save.data.packList);

    for (bundleName in bundles.keys()) {
        var bundleData = bundles.get(bundleName);
        if (bundleData != null && bundleData.songs != null && bundleData.songs.length > 0) {
            baseFree.forceUnlockSongs.push(bundleData.songs[0]);
        }
    }

    baseFree.songs = getSongs();
    trace(baseFree.songs);

    buildBehavMap();
    showSongs();

    if (baseFree.songs.length == 0) {
        trace("No songs are in the shop");
        return;
    }

    for (song in baseFree.songs) {
        tryCallFunc(toSongId(song.name), "onCreate", [this, baseFree]);
    }

    baseFree.createEyes();
    createBG();

    for (song in baseFree.songs) {
        tryCallFunc(toSongId(song.name), "postBgCreate", [this, baseFree]);
    }

    baseFree.createUI();
    moveCovers();
    createBundleSprites();
    createRewatchButton();

    baseFree.onSelectionChanged = onSelectionChanged;
    baseFree.onSongTransitionStarted = onSongTransitionStarted;
    baseFree.onSongTransitionFinished = onSongTransitionFinished;
    baseFree.onAccept = onAccept;
    baseFree.onCustomSongLoad = onCustomSongLoad;

    var lastSong:String = FlxG.save.data.lastShopSong != null ? FlxG.save.data.lastShopSong : "sorry-missclick";

    if (!baseFree.selectSong(lastSong)) {
        baseFree.changeSelection(0);
    }

    baseFree.songTitle.color = FlxColor.BLACK;

    handleIntroSounds();

    if (! FlxG.save.data.hasEnteredShop == true)
        startShopIntro();
}

function handleIntroSounds() {
    FlxG.sound.play(Paths.sound("menu/shop/engine_start"), 0.7, false).pitch = FlxG.random.float(0.7, 1);

    new FlxTimer().start(1, function(_) {
        vroomSound = FlxG.sound.play(Paths.sound("menu/shop/engine_vroom"), 2, true);
        vroomSound.pitch = 0.7;
        FlxTween.tween(vroomSound, {volume: 0}, 10);
    });
}

function getSongs():Array {
    var finalArray:Array = [];
    var list = FreeplaySonglist.get(false).songs;

    for (bundleName in bundles.keys()) {
        var bundle = bundles.get(bundleName);
        if (bundle == null || bundle.songs == null) continue;

        for (songId in bundle.songs) {
            for (song in list) {
                if (toSongId(song.name) != songId) continue;

                var alreadyAdded = false;
                for (existing in finalArray) {
                    if (toSongId(existing.name) == songId) {
                        alreadyAdded = true;
                        break;
                    }
                }

                if (!alreadyAdded) finalArray.push(song);
                break;
            }
        }
    }

    return finalArray;
}

function buildBehavMap() {
    for (song in baseFree.songs) {
        var songId = toSongId(song.name);
        var path = "songs/" + songId + "/shop_data/behaviour";

        if (Assets.exists(path + ".hx")) behaviours.set(songId, importScript(path));
    }
}

function onSelectionChanged(change:Int) {
    playBounceAnim(change);

    if (previousSelected >= 0 && previousSelected < baseFree.songs.length) {
        var previousSong = baseFree.songs[previousSelected];
        tryCallFunc(toSongId(previousSong.name), "onDeselect", [
            this,
            baseFree,
            baseFree.getSongState(previousSelected)
        ]);
    }

    var currentSong = baseFree.songs[baseFree.curSelected];
    currentBundle = getBundleForSong(currentSong.name);
    updateBundleSprite();
    updateBundleMusic();

    if (currentBundle != null) {
        var bundleData = bundles.get(currentBundle);
        if (bundleData != null && bundleData.shopkeeper != null) {
            shopkeeperManager.switchTo(bundleData.shopkeeper, this);
        }
    }

    tryCallFunc(toSongId(currentSong.name), "onSelect", [
        this,
        baseFree,
        baseFree.getSongState(baseFree.curSelected)
    ]);

    previousSelected = baseFree.curSelected;
    positionRewatchButton();
    updateRewatchButton();

    saveSelectedSong();
}

function onSongTransitionStarted() {
    tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onSongTransitionStarted", [this, baseFree]);
}

function onSongTransitionFinished() {
    tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onSongTransitionFinished", [this, baseFree]);
}

function onAccept() {
    var call = tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onAccept", [this, baseFree]);

    if (call.status != "called") tryStartDialogue();
}

function hasSeenDialogue(songName:String):Bool {
    return songName != null && Reflect.field(FlxG.save.data, "seenDialogue_" + songName) == true;
}

function hasDialogue(songName:String):Bool {
    if (songName == null || dialogueScript == null) return false;

    var data = Reflect.field(dialogue, "fullJsonData");
    return data != null && Reflect.hasField(data, songName);
}

function tryStartDialogue() {
    var songName = toSongId(baseFree.songs[baseFree.curSelected].name);

    if (hasSeenDialogue(songName)) {
        tryEnterSong();
        return;
    }

    if (shopkeeperManager.activeShopkeeper == null) {
        tryEnterSong();
        return;
    }

    createDialogue(shopkeeperManager.activeShopkeeper);

    if (dialogue == null) {
        tryEnterSong();
        return;
    }

    dialogue.finished = false;
    pendingSong = songName;
    enteringSong = true;
    replayingDialogue = false;
    dialogueActive = true;

    baseFree.moveFreeze = true;
    baseFree.selectFreeze = true;

    try {
        dialogue.yap(dialogue, songName);
        Reflect.setField(FlxG.save.data, "seenDialogue_" + songName, true);
        FlxG.save.flush();
    } catch (e:Dynamic) {
        trace("Dialogue failed for " + songName + ": " + e);
        recoverShopDialogue();
        tryEnterSong();
    }
}

function tryEnterSong() {
    for (eye in baseFree.eyes) {
        eye.updateHitbox();
        eye.x = FlxG.width - eye.width - 170;
        //eye.y = 150;
    }

    var call = tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onEnter", [this, baseFree]);
    trace(call);

    if (call.status != "called") {
        baseFree.enterSong();
        shopkeeperManager.playAnim("wave");
        FlxTween.tween(shopkeeperManager.activeShopkeeper, {y: shopkeeperManager.activeShopkeeper.y + 500}, 0.75, {ease:FlxEase.backIn});
    }
}

function createDialogue(targetSprite:Dynamic, hands:Dynamic = null) {
    var shopkeeperName = shopkeeperManager.currentShopkeeperName;
    var charTextColor:FlxColor = shopkeeperManager.getTextColor(shopkeeperName);
    var charAnimType:String = shopkeeperManager.getAnimType(shopkeeperName);
    var charVoiceBleep:String = shopkeeperManager.getVoiceBleep(shopkeeperName);

    dialogue = dialogueScript.call("newDialogueManager", [
        currentBundle,
        targetSprite,
        hands,
        {
            yVisibleOffset: -25,
            textboxGraphic: "menus/v2freeplay/textbox",
            boxYVisible: FlxG.height - 215,
            boxYHidden: FlxG.height + 200,
            textPaddingX: 50,
            textAlign: "left",
            animType: charAnimType,
            stopWhenFinish: true,
            textColor: charTextColor,
            voiceBleep: charVoiceBleep
        }
    ]);

    if (dialogue == null) return;
    if (dialogue.textBox != null) add(dialogue.textBox);
    if (dialogue.display != null) add(dialogue.display);
}

function onCustomSongLoad(songName:String) {
    var call = tryCallFunc(toSongId(songName), "customLoad", [baseFree]);
    return call.status == "called";
}

function update(elapsed:Float) {
    if (baseFree == null || baseFree.songs == null || baseFree.songs.length == 0) return;

    var source = baseFree.songTitle;
    var textTargets:Array = [baseFree.songScore, baseFree.songMiss, baseFree.songAcc];
    var i:Int = 0;

    for (target in textTargets) {
        if (target == null) continue;

        target.font = source.font;
        target.size = source.size;
        target.color = source.color;
        target.alignment = source.alignment;
        target.borderStyle = source.borderStyle;
        target.borderSize = source.borderSize;
        target.borderColor = source.borderColor;
        target.scale.set(source.scale.x, source.scale.y);
        target.size = 25;
        target.x = source.x;
        target.y = source.y + 40 * source.scale.y + i * 25;
        i++;
    }

    baseFree.update(elapsed);
    tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "update", [elapsed, this, baseFree]);

    updateRewatchButton();
    updateRewatchHover(elapsed);

    if (rewatchButton != null
        && rewatchButtonShown
        && rewatchButton.active
        && rewatchButton.visible
        && FlxG.mouse.justPressed
        && FlxG.mouse.overlaps(rewatchButton)) {
        replaySelectedDialogue();
    }

    if (dialogue != null && !dialogue.finished) dialogue.update(dialogue, elapsed);

    if (dialogue != null && dialogue.finished && dialogueActive) {
        dialogueActive = false;
        if (shopkeeperManager != null) shopkeeperManager.playAnim("idle", true);

        if (enteringSong && pendingSong != null && !replayingDialogue) {
            enteringSong = false;
            pendingSong = null;
            tryEnterSong();
        } else {
            enteringSong = false;
            pendingSong = null;
            replayingDialogue = false;
            baseFree.moveFreeze = false;
            baseFree.selectFreeze = false;
            FlxTween.tween(shopkeeperManager.activeShopkeeper, {alpha:1},0.25);
        }

        updateRewatchButton();
    }
}

function createBG() {
    var scaleFactor:Float = 0.7;
    var hDisplace:Float = 140;

    bgSprite = new FlxSprite(-95, -430);
    bgSprite.loadGraphic(Paths.image("states/shop/back"));
    bgSprite.scale.set(scaleFactor, scaleFactor);
    bgSprite.updateHitbox();
    bgSprite.screenCenter();
    bgSprite.x += hDisplace;
    add(bgSprite);

    shopkeeperManager.addShopkeepers(this);

    frontSprite = new FlxSprite(50, -150);
    frontSprite.loadGraphic(Paths.image("states/shop/front"));
    frontSprite.scale.set(scaleFactor, scaleFactor);
    frontSprite.updateHitbox();
    frontSprite.screenCenter();
    frontSprite.x += hDisplace;
    add(frontSprite);
}

function showSongs() {
    for (song in baseFree.songs) {
        var songId = toSongId(song.name);
        var call = tryCallFunc(songId, "doShow");

        trace(call.status);

        if (call.status != "called") {
            baseFree.visibleSongList.push(songId);
            trace(baseFree.visibleSongList);
            continue;
        }

        if (call.value) baseFree.visibleSongList.push(songId);
    }
}

function tryCallFunc(song:String, name:String, params:Array<Dynamic> = null):Dynamic {
    var script = behaviours.get(song);

    if (script == null) return {status: "no_script", value: null};

    var func = script.get(name);
    if (func == null || !Reflect.isFunction(func)) return {status: "no_function", value: null};

    return {
        status: "called",
        value: script.call(name, params)
    };
}

function moveCovers() {
    var scale:Float = 0.18;
    var displaceX:Float = -5;
    var displaceY:Float = -10;

    for (cover in baseFree.covers) {
        cover.scale.set(scale, scale);
        cover.updateHitbox();
        cover.x += displaceX;
        cover.y += displaceY;
    }

    var selectedCover = baseFree.covers[baseFree.curSelected];

    baseFree.border.setGraphicSize(Std.int(selectedCover.width + 10), Std.int(selectedCover.height + 10));
    baseFree.border.updateHitbox();
    baseFree.border.makeGraphic(1, 1, FlxColor.BLACK);
    baseFree.titleOffsetY -= 120;
    baseFree.border.x = selectedCover.x - 5;
    baseFree.border.y = selectedCover.y - 5;
}

function clearProgress() {
    for (song in baseFree.songs) {
        FlxG.save.data.clearedSongs.remove(song.name);
    }

    FlxG.save.flush();
}

function getBundleForSong(songName:String):String {
    var songId = toSongId(songName);

    for (bundleName in bundles.keys()) {
        var bundle = bundles.get(bundleName);
        if (bundle != null && bundle.songs != null && bundle.songs.contains(songId)) return bundleName;
    }

    return null;
}

function createBundleSprites() {
    var posX:Float = 5;
    var posY:Float = 10;
    var scale:Float = 0.2;
    var angle:Float = -10;

    for (bundleName in bundles.keys()) {
        var shadow = new FlxSprite();
        shadow.loadGraphic(Paths.image("menus/bundles/" + bundleName));
        shadow.scrollFactor.set(1, 1);
        shadow.scale.set(scale, scale);
        shadow.updateHitbox();
        shadow.visible = false;
        shadow.angle = angle;
        shadow.x = posX + scale * 20;
        shadow.y = posY + scale * 20;
        shadow.antialiasing = true;
        shadow.color = FlxColor.BLACK;
        shadow.alpha = 0.4;

        add(shadow);
        bundleShadows.set(bundleName, shadow);

        var sprite = new FlxSprite();
        sprite.loadGraphic(Paths.image("menus/bundles/" + bundleName));
        sprite.scrollFactor.set(1, 1);
        sprite.scale.set(scale, scale);
        sprite.updateHitbox();
        sprite.visible = false;
        sprite.angle = angle;
        sprite.x = posX;
        sprite.y = posY;
        sprite.antialiasing = true;

        add(sprite);
        bundleSprites.set(bundleName, sprite);
    }
}

function updateBundleSprite() {
    for (bundleName in bundleSprites.keys()) {
        var sprite = bundleSprites.get(bundleName);
        var shadow = bundleShadows.get(bundleName);

        if (sprite != null) sprite.visible = false;
        if (shadow != null) shadow.visible = false;
    }

    var currentSong = baseFree.songs[baseFree.curSelected];
    currentBundle = getBundleForSong(currentSong.name);

    if (currentBundle == null) return;

    var sprite = bundleSprites.get(currentBundle);
    var shadow = bundleShadows.get(currentBundle);

    if (sprite != null) sprite.visible = true;
    if (shadow != null) shadow.visible = true;
}

function createRewatchButton() {
    rewatchButton = new FunkinSprite(0, 0);
    rewatchButton.frames = Paths.getSparrowAtlas("menus/chat");
    rewatchButton.addAnim("idle", "idle", 4, true);
    rewatchButton.playAnim("idle", true);
    rewatchButton.antialiasing = true;
    rewatchButton.scrollFactor.set(0, 0);
    rewatchButton.scale.set(0.5, 0.5);
    rewatchButton.updateHitbox();
    rewatchButton.alpha = 0;
    rewatchButton.visible = false;
    rewatchButton.active = false;

    add(rewatchButton);
    positionRewatchButton();
}

function positionRewatchButton() {
    if (rewatchButton == null || shopkeeperManager.activeShopkeeper == null) return;

    var pos = shopkeeperManager.targetPositions.get(shopkeeperManager.currentShopkeeperName);
    trace(pos);
    rewatchButton.x = FlxG.width - rewatchButton.width * 1.1;
    rewatchButton.y = FlxG.height - rewatchButton.height * 1.1;
}

function updateRewatchButton() {
    if (rewatchButton == null || baseFree == null || baseFree.songs.length == 0) return;

    var songName = toSongId(baseFree.songs[baseFree.curSelected].name);
    var shouldShow = hasSeenDialogue(songName)
        && !dialogueActive
        && !enteringSong
        && !replayingDialogue
        && !baseFree.selectFreeze
        && !baseFree.moveFreeze
        && shopkeeperManager.activeShopkeeper != null;

    rewatchButton.active = shouldShow;
    if (shouldShow == rewatchButtonShown) return;

    rewatchButtonShown = shouldShow;

    if (rewatchFadeTween != null) rewatchFadeTween.cancel();
    if (rewatchHoverTween != null) rewatchHoverTween.cancel();

    if (shouldShow) {
        positionRewatchButton();
        rewatchButton.visible = true;
        rewatchButton.alpha = 0;
        rewatchFadeTween = FlxTween.tween(rewatchButton, {alpha: 1}, 0.25, {ease: FlxEase.quadOut});
    } else {
        rewatchButtonHovered = false;

        rewatchFadeTween = FlxTween.tween(rewatchButton, {alpha: 0}, 0.2, {
            ease: FlxEase.quadIn,
            onComplete: function(tween:FlxTween) {
                if (!rewatchButtonShown && rewatchButton != null) rewatchButton.visible = false;
            }
        });

        rewatchHoverTween = FlxTween.tween(rewatchButton.scale, {x: 0.5, y: 0.5}, 0.12, {ease: FlxEase.quadOut});
    }
}

function updateRewatchHover(elapsed:Float) {
    if (rewatchButton == null) return;

    var hovering = rewatchButtonShown
        && rewatchButton.visible
        && rewatchButton.active
        && FlxG.mouse.overlaps(rewatchButton)
        && rewatchButton.alpha > 0.9;

    rewatchButtonHovered = hovering;

    var targetScale = hovering ? 0.56 : 0.5;
    var lerpAmount = 1 - Math.exp(-12 * elapsed);

    rewatchButton.scale.x = FlxMath.lerp(rewatchButton.scale.x, targetScale, lerpAmount);
    rewatchButton.scale.y = FlxMath.lerp(rewatchButton.scale.y, targetScale, lerpAmount);
}

function replaySelectedDialogue() {
    if (dialogueActive || enteringSong || replayingDialogue || baseFree.selectFreeze || baseFree.moveFreeze) return;
    if (shopkeeperManager.activeShopkeeper == null) return;

    var songName = toSongId(baseFree.songs[baseFree.curSelected].name);
    if (!hasSeenDialogue(songName)) return;

    createDialogue(shopkeeperManager.activeShopkeeper);
    if (dialogue == null) return;

    dialogue.finished = false;
    pendingSong = null;
    enteringSong = false;
    replayingDialogue = true;
    dialogueActive = true;

    baseFree.moveFreeze = true;
    baseFree.selectFreeze = true;

    rewatchButton.active = false;
    rewatchButton.visible = false;
    rewatchButton.alpha = 0;
    rewatchButtonShown = false;

    try {
        dialogue.yap(dialogue, songName);
    } catch (e:Dynamic) {
        trace("Dialogue replay failed for " + songName + ": " + e);
        recoverShopDialogue();
    }
}

function recoverShopDialogue() {
    dialogueActive = false;
    enteringSong = false;
    replayingDialogue = false;
    pendingSong = null;

    baseFree.moveFreeze = false;
    baseFree.selectFreeze = false;

    if (shopkeeperManager != null) shopkeeperManager.playAnim("idle", true);
}

function playBounceAnim(int:Int) {
    FlxG.camera.shake(0.003, 0.07);
    FlxG.sound.play(Paths.sound("menu/shop/scroll"), 0.6, false).pitch = FlxG.random.float(0.9, 1.1);

    carSound = FlxG.sound.play(
        Paths.sound("menu/shop/car_bounce" + Std.int(FlxG.random.int(1, 5))),
        0.7,
        false
    );
    carSound.pitch = FlxG.random.float(0.8, 1);
    FlxTween.tween(carSound, {volume: 0}, 2);

    FlxTween.cancelTweensOf(FlxG.camera.scroll);
    FlxTween.cancelTweensOf(FlxG.camera);
    FlxG.camera.scroll.y = -10;
    FlxG.camera.angle = int * FlxG.random.float(-0.3, 1);
    FlxTween.tween(FlxG.camera.scroll, {y: 0}, 0.75, {ease: FlxEase.elasticOut});
    FlxTween.tween(FlxG.camera, {angle: 0}, 0.75, {ease: FlxEase.elasticOut});
}

function saveSelectedSong() {
    if (baseFree == null || baseFree.songs.length == 0) return;

    var song = baseFree.songs[baseFree.curSelected];
    FlxG.save.data.lastShopSong = toSongId(song.name);
    FlxG.save.flush();
}

var currentMusicBundle:String = null;

function updateBundleMusic() {
    if (currentBundle == null || currentBundle == currentMusicBundle) return;

    currentMusicBundle = currentBundle;

    FlxG.sound.music.stop();

    baseFree.music = currentBundle;
    baseFree.playSong();
}
