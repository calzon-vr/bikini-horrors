import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.FlxG;

var modchartActive:Bool = false;
var startStep:Int = 0;
//Onscreen pos between 0-1
var playerXRatio:Float = 0.75; 

var noteJumpTimers:Array<Array<Float>> = [[0, 0, 0, 0], [0, 0, 0, 0]];
var noteXOffsets:Array<Array<Float>> = [[0, 0, 0, 0], [0, 0, 0, 0]];
var noteTargetAngles:Array<Array<Float>> = [[0, 0, 0, 0], [0, 0, 0, 0]];

var opponentBasePositions:Array<Float> = [0, 0, 0, 0];
var playerBaseY:Float = 0.0;
var opponentBaseY:Float = 0.0;
var positionsSaved:Bool = false;

var globalBeatDirection:Int = 1;
var jumpDuration:Float = 0.0;
var jumpHeight:Float = -20.0;
var sideMovement:Float = 3.0; 

function postUpdate(elapsed:Float) {
    var opponentStrum = strumLines.members[0];
    var playerStrum = strumLines.members[1];

    if (!positionsSaved){
        for (i in 0...opponentStrum.members.length) {
            if (opponentStrum.members[i] != null) opponentBasePositions[i] = opponentStrum.members[i].x;
        }
        
        playerBaseY = playerStrum.members[0].y;
        opponentBaseY = opponentStrum.members[0].y;
        
        positionsSaved = true;
    }

    processStrumline(playerStrum, 0, elapsed, true, playerBaseY);
    processStrumline(opponentStrum, 1, elapsed, false, opponentBaseY);

}

function processStrumline(strumLine:Dynamic, arrayID:Int, elapsed:Float, isPlayer:Bool, baseY:Float) {
    var noteWidth:Int = 112;
    var spacing:Int = 4;     
    var totalWidth:Int = (noteWidth * 4) + (spacing * 3);
    var targetStrumX = (FlxG.width * playerXRatio) - (totalWidth / 2);

    for (i in 0...strumLine.members.length) {
        var receptor = strumLine.members[i];
        if (receptor == null) continue;

        var baseIndividualX = isPlayer ? targetStrumX + (i * (noteWidth + spacing)) : opponentBasePositions[i];

        if (modchartActive) {
            if (noteJumpTimers[arrayID][i] < 1.0) {
                noteJumpTimers[arrayID][i] = Math.min(1.0, noteJumpTimers[arrayID][i] + (elapsed / jumpDuration));
            }

            var progress = noteJumpTimers[arrayID][i];
            var jumpCurve = 4 * progress * (1 - progress);

            receptor.x = baseIndividualX + (noteXOffsets[arrayID][i] * Math.sin(progress * Math.PI));
            receptor.y = baseY + (jumpHeight * jumpCurve); 
            receptor.angle = noteTargetAngles[arrayID][i] * (1.0 - progress);
        } else {
            if (isPlayer) receptor.x = baseIndividualX;
            if (positionsSaved) receptor.y = baseY;
            receptor.angle = 0;
        }
    }

    if (strumLine.notes?.members != null) {
        for (note in strumLine.notes.members) {
            if (note == null) continue;
            var targetReceptor = strumLine.members[note.strumID]; 
            if (targetReceptor != null) {
                note.alpha = targetReceptor.alpha;
                //note.visible = targetReceptor.visible;
            }
        }
    }
}

public function activateChaoticBouncing(hideOpponent:Bool) {
    modchartActive = true;
    startStep = curStep;
    globalBeatDirection = 1;
    jumpDuration = (Conductor.stepCrochet / 1000) * 3.6;
}

public function deactivateChaoticBouncing() {
    modchartActive = false;
}

function applyStepLogic(currentStep:Int) {
    //Applies every 4 steps, thank you 4/4 time signature...
    if ((currentStep - startStep) % 4 != 0) return;

    globalBeatDirection = -globalBeatDirection;

    //We don't wanna parse GF so we substract 1 from length
    for (arrayID in 0...strumLines.members.length - 1) {
        trace("we are parsing the strumline of number " + arrayID);
        var strumLine = strumLines.members[arrayID];

        for (i in 0...strumLine.members.length) {
            trace(i);
            noteJumpTimers[arrayID][i] = 0.0; 
            var noteDir = ((i % 2 == 0) ? 1 : -1) * globalBeatDirection;
            var randomForce = FlxG.random.float(0.8, 1.25);

            noteXOffsets[arrayID][i] = (sideMovement * noteDir) * randomForce;
            noteTargetAngles[arrayID][i] = (7 * noteDir) * FlxG.random.float(0.6, 1.2);
        }
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1268:
            fadeStrumline(0, 0, 0.25);
            fadeStrumline(1, 0, 0.25);
            FlxTween.tween(healthBar, {alpha: 0}, 0.25);
            FlxTween.tween(healthBarBG, {alpha: 0}, 0.25);
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
            scoreTxt.alpha = 0;

        case 1406:
            fadeStrumline(0, 1, 0.25);
            fadeStrumline(1, 1, 0.25);
            FlxTween.tween(healthBar, {alpha: 1}, 0.25);
            FlxTween.tween(healthBarBG, {alpha: 1}, 0.25);
            FlxTween.tween(iconP1, {alpha: 1}, 0.25);
            FlxTween.tween(iconP2, {alpha: 1}, 0.25);
            accuracyTxt.alpha = 1;
            missesTxt.alpha = 1;
            scoreTxt.alpha = 1;

        case 1766:
            fadeStrumline(0, 0.666, 0.25);
            var targetRatio = 0.75 - 0.0833;
            FlxTween.num(playerXRatio, targetRatio, 0.25, {ease: FlxEase.quartOut}, function(v:Float) playerXRatio = v);

        case 1770:
            fadeStrumline(0, 0.333, 0.25);
            var targetRatio = 0.75 - (0.0833 * 2);
            FlxTween.num(playerXRatio, targetRatio, 0.25, {ease: FlxEase.quartOut}, function(v:Float) playerXRatio = v);

        case 1774:
            fadeStrumline(0, 0, 0.25);
            fadeStrumline(1, 0.9, 0.25);
            FlxTween.num(playerXRatio, 0.5, 0.25, {ease: FlxEase.quartOut}, function(v:Float) playerXRatio = v);

        case 290:
            deactivateChaoticBouncing();

        case 2116:
            fadeStrumline(0, 0, 0);
            fadeStrumline(1, 0, 0);
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;
            scoreTxt.alpha = 0;
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            iconP1.alpha = 0;
            iconP2.alpha = 0;
    }

    if (modchartActive)
        applyStepLogic(curStep);
}

function fadeStrumline(id:Int, val:Float = 0, duration:Float = 1) {
    var line = strumLines?.members[id];

    for (strum in line.members) {

        if (duration <= 0) {
            strum.alpha = val;
            strum.visible = (val > 0);
        } else {
            FlxTween.cancelTweensOf(strum.alpha);
            FlxTween.tween(strum, {alpha: val}, duration, {
                ease: FlxEase.quartOut,
                onComplete: function(_) strum.visible = (val > 0)
            });
        }
    }
}