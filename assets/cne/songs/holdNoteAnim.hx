// Codename normally calls playSingAnim with forceAnim=true for every sustain
// piece. Characters with holdNoteAnim="true" skip those forced replays and
// hold the last frame. Adding holdNoteAnimLoop="true" makes frames 3+ loop.

var holdNoteAnimStates:Array<Dynamic> = [];

function usesHoldNoteAnim(character):Bool {
	if (character == null || character.extra == null
		|| !character.extra.exists("holdNoteAnim"))
		return false;

	return Std.string(character.extra.get("holdNoteAnim")).toLowerCase() == "true";
}

function usesHoldNoteAnimLoop(character):Bool {
	if (character == null || character.extra == null
		|| !character.extra.exists("holdNoteAnimLoop"))
		return false;

	return Std.string(character.extra.get("holdNoteAnimLoop")).toLowerCase() == "true";
}

function getHoldState(character):Dynamic {
	for (state in holdNoteAnimStates)
		if (state.character == character)
			return state;

	return null;
}

function stopHoldState(character):Void {
	var state = getHoldState(character);
	if (state == null)
		return;

	if (state.animation != null)
		state.animation.looped = state.originalLooped;

	holdNoteAnimStates.remove(state);
}

function startHoldState(character, animation):Void {
	var oldState = getHoldState(character);
	if (oldState != null) {
		if (oldState.animation == animation)
			return;

		stopHoldState(character);
	}

	holdNoteAnimStates.push({
		character: character,
		animation: animation,
		originalLooped: animation.looped,
		loopFromFrameThree: usesHoldNoteAnimLoop(character)
	});

	// Always let the complete animation play once before entering frame 3+.
	animation.looped = false;
}

function onNoteHit(event):Void {
	if (event.cancelled || event.animCancelled || event.characters == null)
		return;

	// The built-in No Anim Note script loads after root song scripts.
	if (event.noteType == "No Anim Note")
		return;

	if (!event.note.isSustainNote) {
		for (character in event.characters)
			stopHoldState(character);
		return;
	}

	var customCharacters:Array<Dynamic> = [];
	var normalCharacters:Array<Dynamic> = [];

	for (character in event.characters) {
		if (usesHoldNoteAnim(character))
			customCharacters.push(character);
		else if (character != null)
			normalCharacters.push(character);
	}

	if (customCharacters.length == 0)
		return;

	// This replaces PlayState.goodNoteHit's sustain animation branch.
	event.preventAnim();

	for (character in customCharacters) {
		var expectedName = character.getSingAnim(event.direction, event.animSuffix);
		if (!character.hasAnim(expectedName))
			expectedName = character.getSingAnim(event.direction);

		var currentAnimation = character.animation.curAnim;

		// A simultaneous/new sustain direction still begins like a normal note.
		// Repeated pieces of the same sustain never replay it.
		if (currentAnimation == null || currentAnimation.name != expectedName) {
			character.playSingAnim(event.direction, event.animSuffix,
				character.lastAnimContext, event.forceAnim);
			currentAnimation = character.animation.curAnim;
		}

		if (currentAnimation != null && currentAnimation.name == expectedName)
			startHoldState(character, currentAnimation);

		// Character.playAnim normally updates this on every sustain replay.
		// Since those replays are now blocked, reproduce only that bookkeeping.
		character.lastHit = Conductor.songPosition;
	}

	// preventAnim applies to the whole event. Preserve Codename's original
	// behavior for any non-opted-in character sharing this strumline.
	for (character in normalCharacters)
		character.playSingAnim(event.direction, event.animSuffix,
			character.lastAnimContext, event.forceAnim);
}

function onPlayerMiss(event):Void {
	if (event.note == null || !event.note.isSustainNote
		|| event.characters == null)
		return;

	for (character in event.characters)
		stopHoldState(character);
}

function postUpdate(elapsed:Float):Void {
	var i:Int = holdNoteAnimStates.length - 1;

	while (i >= 0) {
		var state = holdNoteAnimStates[i];
		var currentAnimation = state.character.animation.curAnim;

		// A new note, dance, event animation, or character change owns playback.
		if (currentAnimation == null || currentAnimation != state.animation) {
			if (state.animation != null)
				state.animation.looped = state.originalLooped;
			holdNoteAnimStates.splice(i, 1);
		} else if (state.loopFromFrameThree
			&& currentAnimation.finished && currentAnimation.numFrames > 2) {
			// Flixel frames are zero-based: index 2 is the visible third frame.
			// play() retains the animation's original frame rate.
			currentAnimation.play(true, currentAnimation.reversed, 2);
		}

		i--;
	}
}

function destroy():Void {
	for (state in holdNoteAnimStates)
		if (state.animation != null)
			state.animation.looped = state.originalLooped;

	holdNoteAnimStates = [];
}
