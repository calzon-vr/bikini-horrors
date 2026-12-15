import flixel.FlxG;
import openfl.geom.Matrix;
function applyMatrix(cam:flixel.FlxCamera):Void {
    var smX:Float = FlxG.scaleMode.scale.x;
    var smY:Float = FlxG.scaleMode.scale.y;
    var hw:Float = cam.width  * 0.5;
    var hh:Float = cam.height * 0.5;
    cam.flashSprite.x -= cam._flashOffset.x;
    cam.flashSprite.y -= cam._flashOffset.y;
    var fsX:Float = cam.flashSprite.x;
    var fsY:Float = cam.flashSprite.y;

    var m:Matrix = new Matrix();
    m.translate(-hw, -hh);
    m.scale(cam.scaleX, cam.scaleY);
    m.rotate(cam.angle * (Math.PI / 180));
    m.translate(hw, hh);
    m.translate(fsX, fsY);
    m.scale(smX, smY);

    cam.canvas.transform.matrix = m;
    cam.canvas.__transformDirty = true;
    cam.flashSprite.rotation = 0;

    cam.flashSprite.x = hw * smX;
    cam.flashSprite.y = hh * smY;

    cam._flashOffset.x = smX;
    cam._flashOffset.y = smY;
}

var _updateListener:Void->Void;

function onCreate():Void {
    _updateListener = function():Void {
        applyMatrix(game.camGame);
        applyMatrix(game.camHUD);
    };
    FlxG.signals.postUpdate.add(_updateListener);

}

function onDestroy():Void {
    FlxG.signals.postUpdate.remove(_updateListener);
    _updateListener = null;
}
