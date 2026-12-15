/**
	a Huge, GIANT, HUMONGUS thank you to Daniel @peepeemann69 for the help with this script!
	I (cam duskiewhy) don't use codename, and I would definitely have done this 9999x worse than this
	I did not write this !!! Daniel did !!
	thanks friend  :  ]

	https://x.com/peepeemann69
	https://www.youtube.com/@peepeemann69
**/

var newNoteSkinFilePath:String = 'game/notes/phonk_skin';
var oldNoteSkinFilePath:String = 'game/notes/default';
final daPixelZoom = 6;

function changeNoteSkin() {
	for (strumLine in strumLines.members) {
		for (strum in strumLine.members) {
			if (strum != null) {
				changeStrumSkinREAL(strum);
			}
		}

		for (note in strumLine.notes) {
			if (note != null) {
				changeNoteSkinREAL(note);
			}
		}
	}
}

function changeStrumSkinREAL(strum){
	strum.loadGraphic(Paths.image(newNoteSkinFilePath), true, 17, 17);
	var maxCol = Math.floor(strum.graphic.width / 17);
	var strumID = strum.ID % maxCol;

	strum.animation.add("static", [strumID]);
	strum.animation.add("pressed", [maxCol + strumID, (maxCol*2) + strumID], 12, false);
	strum.animation.add("confirm", [(maxCol*3) + strumID, (maxCol*4) + strumID], 24, false);
	strum.animation.play('static');

	var strumScale = strumLines.members[event.player].strumScale;
	strum.scale.set(daPixelZoom*strumScale, daPixelZoom*strumScale);
	strum.updateHitbox();
	strum.antialiasing = false;
}

function changeNoteSkinREAL(note) {
	if (note.isSustainNote) {
		note.loadGraphic(Paths.image(newNoteSkinFilePath + '_END'), true, 7, 6);
		var maxCol = Math.floor(note.graphic.width / 7);
		if (note.isSustainNote && note.prevNote != null){
			note.animation.add("holdend", [note.strumID % maxCol]);
			note.animation.play('holdend');
		}else{
			note.animation.add("hold", [(note.strumID % maxCol) + 4]);
			note.animation.play('hold');
		}

	} else {
		note.loadGraphic(Paths.image(newNoteSkinFilePath), true, 17, 17);
		var maxCol = Math.floor(note.graphic.width / 17);
		note.animation.add("scroll", [4 + note.noteData]);
		note.animation.play('scroll');
	}
	var strumScale = note.strumLine.strumScale;
	note.scale.set(daPixelZoom*strumScale, daPixelZoom*strumScale);
	note.updateHitbox();
	note.antialiasing = false;
}

function changeNoteSkinBack() {
	for (strumLine in strumLines.members) {
		for (strum in strumLine.members) {
			if (strum != null) {
				changeStrumSkinBackREAL(strum);
			}
		}

		for (note in strumLine.notes) {
			if (note != null) {
				changeNoteSkinBackREAL(note);
			}
		}
	}
}

var directions:Array<String> = ["left", "down", "up", "right"];
var colors:Array<String> = ["purple", "blue", "green", "red"];
function changeStrumSkinBackREAL(strum){
    strum.frames = Paths.getSparrowAtlas(oldNoteSkinFilePath);
    strum.animation.addByPrefix("static", "arrow" + directions[strum.ID].toUpperCase());
    strum.animation.addByPrefix("pressed", directions[strum.ID] + " press", 24, false);
    strum.animation.addByPrefix("confirm", directions[strum.ID] + " confirm", 24, false);
    strum.animation.play('static');
	strum.setGraphicSize(Std.int((strum.width * Flags.DEFAULT_NOTE_SCALE) * 1));
    strum.updateHitbox();
}

function changeNoteSkinBackREAL(note) {
    final currentAnim:String = note.animation.name; 

    note.frames = Paths.getSparrowAtlas(oldNoteSkinFilePath);
	var color:String = colors[note.strumID % 4];
    note.animation.addByPrefix('scroll', '${color}0', 24, false);
    note.animation.addByPrefix('hold', '${color} hold piece', 24, false);
    note.animation.addByPrefix('holdend', '${(color == "purple" ? "pruple end hold" : color + " hold end")}0', 24, false);
    note.animation.play(currentAnim, true);
	if(currentAnim == 'holdend' && note.nextNote != null)
		if(note.nextNote.isSustainNote) note.animation.play('hold');

    note.scale.set(0.7, 0.7);
	note.updateHitbox();
}


 //function onNoteHit(e)
     //if (splashSkin == null) e.showSplash = false;