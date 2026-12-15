

import openfl.display.BlendMode;

function postCreate(){
    camZooming = true;



    CORTINAS.playAnim("abrir", true);
    CORTINAS.alpha = 0.01;

    blackOverlay = new FlxSprite();
        blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
        blackOverlay.scrollFactor.set(0, 0);
        blackOverlay.alpha = 1;
        blackOverlay.cameras = [camHUD];
        add(blackOverlay);

    lucecitas.blend = BlendMode.OVERLAY;

    lucecitas.y = lucecitas.y - 1700;

    CHEZZAR.playAnim("MUERTO", true);

    bolasangel.y = bolasangel.y - 2000;

    PUBLICO2.alpha = 0.01;

    PUBLICO1.y = PUBLICO1.y + 500;
    PUBLICO2.y = PUBLICO2.y + 500;
    sillaspublico.y = sillaspublico.y + 500;

}

function onSongStart() {
    remove(blackOverlay);
    blackOverlay.destroy();
}

function stepHit() { 

    if (curStep == 512) {
        FlxTween.tween(elmejor, {alpha: 1}, 0.8);
    }

    if (curStep == 530) {
        FlxTween.tween(lucecitas, {y: lucecitas.y + 1700}, 1.3, {ease: FlxEase.quadInOut});
    }

    if (curStep == 588) {
        bolaspelota.playAnim("caer", true);
        bolaspelota.alpha = 1;
    }


    if (curStep == 588) {
        FlxTween.tween(lucecitas, {y: lucecitas.y + 100}, 1, {ease: FlxEase.quintInOut});
        FlxTween.tween(lucecitas, {x: lucecitas.x + 2300}, 1, {ease: FlxEase.quintInOut});
    }

    if (curStep == 608) {
        FlxTween.tween(lucecitas, {y: lucecitas.y - 50}, 1, {ease: FlxEase.quintInOut});
        FlxTween.tween(lucecitas, {x: lucecitas.x - 1350}, 1, {ease: FlxEase.quintInOut});
    }

    if (curStep == 648) {
        lucecitas.alpha = 0;
        elmejor.alpha = 0;
    }


    if (curStep == 1036) {
        CORTINAS.playAnim("abrir", true);
    }

    if (curStep == 920) {
        CORTINAS.alpha = 1;
        CORTINAS.playAnim("cerrar", true);

        PUBLICO1.playAnim("anim", true);
        FlxTween.tween(PUBLICO1, {y: PUBLICO1.y - 1510}, 1, {ease: FlxEase.quintOut});
        FlxTween.tween(sillaspublico, {y: sillaspublico.y - 1510}, 1, {ease: FlxEase.quintOut});
    }

    if (curStep == 1041) {
        CORTINAS.alpha = 0.01;
    }

    if (curStep == 1044) {
        FlxTween.tween(PUBLICO1, {y: PUBLICO1.y + 1510}, 1, {ease: FlxEase.quintIn});
        FlxTween.tween(sillaspublico, {y: sillaspublico.y + 1510}, 1, {ease: FlxEase.quintIn});
    }

    if (curStep == 2152) {
        CORTINAS.alpha = 1;
        CORTINAS.playAnim("cerrar", true);

        FlxTween.tween(PUBLICO2, {y: PUBLICO2.y - 1510}, 1, {ease: FlxEase.quintOut});
        FlxTween.tween(sillaspublico, {y: sillaspublico.y - 1510}, 1, {ease: FlxEase.quintOut});
    }

    if (curStep == 2166) {
        PUBLICO2.playAnim("anim", true);
    }

    if (curStep == 1000) {
        teatrofondo1.alpha = 0;
        teatrofondoacto2.alpha = 1;

        bolaspelota.alpha = 0;
    }

    

    if (curStep == 1719) {
        teatrofondoacto2.alpha = 0;
        teatrofondoacto3.alpha = 1;

        elmejor.alpha = 1;

        focos1.alpha = 0;
        focosacto3.alpha = 1;

        PUBLICO1.alpha = 0;
        PUBLICO2.alpha = 1;
    }

    if (curStep == 1784) {
        FlxTween.tween(elmejor, {alpha: 0}, 0.8);
    }

    if (curStep == 1902) {
        FlxTween.tween(bolasangel, {y: bolasangel.y + 2000}, 1, {ease: FlxEase.quadInOut});
    }

    if (curStep == 1916) {
        bolasangel.playAnim("TODAENTERA", true);
    }


    if (curStep == 2760){
        saveSongScore();
    }

    if (curStep == 2768) {
        FlxG.switchState(new ModState("AfterOdiseaState"));
    }
}