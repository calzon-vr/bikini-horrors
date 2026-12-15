var red;

function postCreate()
{
    camZooming = true;
    
    red = new FlxSprite();
    red.makeGraphic(1280, 720, 0xFFFF0000);
    red.scrollFactor.set(0, 0);
    red.scale.x = 5;
    red.scale.y = 5;
    red.alpha = 1;
    red.cameras = [camGame];
    insert(0, red);
    add(red);

    suelo2.y = suelo2.y + 1700;
    suelo3.y = suelo3.y + 1700;
    suelo4.y = suelo4.y + 1700;
}

function stepHit(curStep:Int) {

    if (curStep == 512) {
        guater_house.alpha = 0;
    }

    if (curStep == 521) {
        for (strum in playerStrums.members)
                if (strum != null) strum.alpha = 1;

            for (strum in cpuStrums.members)
                if (strum != null) strum.alpha = 1;

            for (strumLine in strumLines) {
                for (note in strumLine.notes) {
                    note.alpha = 1;
                }
            }
    }

    if (curStep == 775) {
        FlxTween.tween(suelo2, {y: suelo2.y - 1700}, 3, {ease: FlxEase.quintOut});
        FlxTween.tween(suelo3, {y: suelo3.y - 1700}, 3.2, {ease: FlxEase.quintOut});
        FlxTween.tween(suelo4, {y: suelo4.y - 1700}, 3.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1440) {
        suelo1.alpha = 0;
        suelo2.alpha = 0;
        suelo3.alpha = 0;
        suelo4.alpha = 0;
        cielo.alpha = 0;
        blancura.alpha = 1;
    }

    if (curStep == 1968) {
        blancura.alpha = 0;
        retro_suelo.alpha = 0;
        carretera.alpha = 0;
        retro_edificio1.alpha = 0;
        retro_edificio2.alpha = 0;
        cielo_ciudad.alpha = 0;
        retrocrowd.alpha = 0;
        nubes.alpha = 0;
    }

    if (curStep == 2224) {
        cheer.alpha = 1;
        cheer2.alpha = 1;
        cheer3.alpha = 1;
        cheer4.alpha = 1;
        cheer5.alpha = 1;
        cheer6.alpha = 1;
    }
}