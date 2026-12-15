import flixel.FlxG;
import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import funkin.options.keybinds.KeybindsOptions;
import funkin.options.OptionsMenu;
import funkin.menus.FreeplayState;
import funkin.menus.StoryMenuState;

var pauseCam:FlxCamera;
var canUse:Bool = true;

var menuOptions:Array<String> = [
    "resume",
    "restart",
    "controls",
    "options",
    "pokemon",
    "exit"
];

var buttons:Array<FlxSprite> = [];
var labels:Array<FlxSprite> = [];
var icons:Array<FlxSprite> = [];

var selectedRow:Int = 0;
var selectedColumn:Int = 0;
var scale:Float = FlxG.height / 192;
var bounceTime:Float = 0;

function create(event) {
    event.cancel();
    event.music = "pause_abuela";
    canUse = true;


    camera = pauseCam = new FlxCamera();
    pauseCam.bgColor = FlxColor.TRANSPARENT;
    FlxG.cameras.add(pauseCam, false);
    cameras = [pauseCam];
    pauseCam.zoom = scale;
    pauseCam.scroll.set(171 - (FlxG.width / 2), 96 - (FlxG.height / 2));

    var bg = new FlxSprite(0, 0);
    bg.loadGraphic(Paths.image("menus/pause/abuela/pause_bg"));
    bg.antialiasing = false;
    bg.pixelPerfectRender = true;
    add(bg);

    var buttonStartX:Float = 6;
    var buttonStartY:Float = 24;
    var columnSpacing:Float = 119;
    var rowSpacing:Float = 48;

    for (i in 0...menuOptions.length) {
        var column:Int = Std.int(i / 3);
        var row:Int = i % 3;
        var buttonX:Float = buttonStartX + column * columnSpacing;
        var buttonY:Float = buttonStartY + row * rowSpacing;

        var button = new FlxSprite(buttonX, buttonY);
        button.loadGraphic(Paths.image("menus/pause/abuela/button"));
        button.antialiasing = false;
        button.pixelPerfectRender = true;
        add(button);
        buttons.push(button);

        var icon = new FlxSprite(buttonX + 7, buttonY + 6);
        icon.loadGraphic(Paths.image("menus/pause/abuela/icons/" + menuOptions[i]));
        icon.antialiasing = false;
        icon.pixelPerfectRender = true;
        add(icon);
        icons.push(icon);

        var label = new FlxSprite(buttonX + 45, buttonY + 17);
        label.loadGraphic(Paths.image("menus/pause/abuela/text/" + menuOptions[i]));
        label.antialiasing = false;
        label.pixelPerfectRender = true;
        add(label);
        labels.push(label);
    }

    pauseCam.y = FlxG.height;
    FlxTween.tween(pauseCam, {y: 0}, 0.5, {ease: FlxEase.quartOut});
    FlxG.sound.play(Paths.sound("menu/abuela/open"), 0.5);

    updateSelection();
}

function updateSelection() {
    bounceTime = 0;

    for (i in 0...menuOptions.length) {
        var column:Int = Std.int(i / 3);
        var row:Int = i % 3;
        var isSelected:Bool = row == selectedRow && column == selectedColumn;

        buttons[i].alpha = 1;
        labels[i].alpha = 1;
        icons[i].alpha = 1;

        if (!isSelected) {
            var buttonY:Float = 24 + row * 48;
            icons[i].y = buttonY + 6;
        }

        var imgPath:String = isSelected
            ? "menus/pause/abuela/selected_button"
            : "menus/pause/abuela/button";

        buttons[i].loadGraphic(Paths.image(imgPath));
        buttons[i].antialiasing = false;
        buttons[i].color = FlxColor.WHITE;
    }
}

function update(elapsed:Float) {
    var moved:Bool = false;

    if (canUse) {
        if (controls.LEFT_P && selectedColumn != 0) {
            selectedColumn = 0;
            moved = true;
        } else if (controls.RIGHT_P && selectedColumn != 1) {
            selectedColumn = 1;
            moved = true;
        }

        if (controls.UP_P) {
            selectedRow--;

            if (selectedRow < 0)
                selectedRow = 0;
            else
                moved = true;
        } else if (controls.DOWN_P) {
            selectedRow++;

            if (selectedRow > 2)
                selectedRow = 2;
            else
                moved = true;
        }

        if (moved) {
            FlxG.sound.play(Paths.sound("menu/abuela/scroll"), 0.5);
            updateSelection();
        }
    }

    bounceTime += elapsed * 5;

    var selectedIndex:Int = selectedColumn * 3 + selectedRow;
    var baseIconY:Float = 24 + selectedRow * 48 + 6;
    var jumpOffset:Float = -Math.abs(Math.sin(bounceTime)) * 2;

    icons[selectedIndex].y = Math.round(baseIconY + jumpOffset);

    if (canUse) {
        if (controls.ACCEPT)
            selectCustomOption();

        if (controls.BACK_P)
            close();
    }
}

function selectCustomOption() {
    var index:Int = selectedColumn * 3 + selectedRow;

    switch (index) {
        case 0:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/cancel"), 0.5);
            FlxTween.cancelTweensOf(pauseCam);
            FlxTween.tween(pauseCam, {y: FlxG.height}, 0.5, {
                ease: FlxEase.quartIn,
                onComplete: function(_) {
                    close();
                }
            });

        case 1:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/accept"), 0.5);
            new FlxTimer().start(0.7, function(_) {
                FlxG.switchState(new PlayState());
            });

        case 2:
            FlxG.sound.play(Paths.sound("menu/abuela/accept"), 0.5);
            new FlxTimer().start(0.7, function(_) {
                openSubState(new KeybindsOptions());
            });

        case 3:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/accept"), 0.5);
            new FlxTimer().start(0.7, function(_) {
                FlxG.switchState(new OptionsMenu(function(_) {
                    FlxG.switchState(new PlayState());
                }));
            });

        case 4:
            FlxG.sound.play(Paths.sound("menu/abuela/deny"), 0.5);

        case 5:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/save"), 0.5);
            new FlxTimer().start(1, function(_) {
                FlxG.game._requestedState = new ModState("VersionHandler");
            });
    }
}

function destroy() {
    if (pauseCam != null && FlxG.cameras.list.contains(pauseCam))
        FlxG.cameras.remove(pauseCam, true);
}
