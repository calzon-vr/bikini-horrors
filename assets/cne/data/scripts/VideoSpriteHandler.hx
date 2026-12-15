// helper script for creating and managing basic FlxVideoSprites

/*
var videoHandler:Script = importScript('data/scripts/VideoSpriteHandler');
var exampleVideo:FlxVideoSprite = videoHandler.call("createVideo", ["exampleVideoFileName", ["example", "options"] ]);
*/
import funkin.backend.scripting.Script;
import hxvlc.flixel.FlxVideoSprite;

var videos:Array<FlxVideoSprite> = [];

var isPlayState:Bool = this is PlayState;

function createVideo(name:String, o:Array<String>) {
	final options:Array<String> = o; // strange things were happening

	var video:FlxVideoSprite = new FlxVideoSprite(0, 0);
	video.antialiasing = true;
	if (isPlayState) {
		video.cameras = [camHUD];
	}

	video.bitmap.onFormatSetup.add(function():Void {
		if (video.bitmap != null && video.bitmap.bitmapData != null) {
			if (options.contains('notPerfectAutoSize')){
				video.setGraphicSize(FlxG.width, FlxG.height);
				video.updateHitbox();
				video.screenCenter();
			}else if (!options.contains('noAutoSize')) {
				final scale:Float = Math.min(FlxG.width / video.bitmap.bitmapData.width, FlxG.height / video.bitmap.bitmapData.height);

				video.setGraphicSize(video.bitmap.bitmapData.width * scale, video.bitmap.bitmapData.height * scale);
				video.updateHitbox();
				video.screenCenter();
			} 
			video.bitmap.mute = !options.contains('audio');
		}
	});
	if (!options.contains('persist')) video.bitmap.onEndReached.add(video.destroy);
	video.load(Paths.video(name), options.contains('loop') ? ["input-repeat=65535"] : null);

	if (!options.contains('noQuickStart')) { // disable if you're not starting the video as soon as you add() it to PlayState.
		video.play();
		video.pause();
	}

	videos.push(video);

	return video;
}

function onGamePause() {
	for (video in videos) {
		video.pause();
	}
}

function onSubstateClose() {
	if (paused) {
		for (video in videos) {
			if (members.indexOf(video) >= 0) {
				video.resume();
			}
		}
	}
}

function onFocus() {
	if (!FlxG.autoPause) return;
	for (video in videos) {
		if ((isPlayState && paused) || members.indexOf(video) < 0) {
			video.pause();
		}
	}
}

var lastSpeed:Float = 1;
function update() { // super really buggy. probably just avoid exiting super speed during a video.
	if (lastSpeed == FlxG.timeScale) {
		return;
	}
	lastSpeed = FlxG.timeScale;
	for (video in videos) {
		video.bitmap?.rate = FlxG.timeScale;
	}
}