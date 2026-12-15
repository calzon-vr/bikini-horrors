
import flixel.FlxG;
import funkin.savedata.FunkinSave;
import funkin.menus.FreeplayState.FreeplaySonglist;
import baseFreeplay;

class SaveChecker
{
    public static function hasSave():Bool
    {
        return FlxG.save != null && FlxG.save.data != null && FlxG.save.data.clearedSongs != null;
    }
    
    public static function getAllStorySongs():Array<String>
    {
        var songs:Array<String> = [];

        songs = songs.concat(BaseFreeplay.v1List);
        songs = songs.concat(BaseFreeplay.v2List);
        songs = songs.concat(BaseFreeplay.v3List);

        songs.push("corre-corre-que-te-pillo");

        return songs;
    }

    public static function completeEverything():Void
    {
        if (FlxG.save.data.clearedSongs == null)
            FlxG.save.data.clearedSongs = [];

        var cleared:Array<String> =
            cast FlxG.save.data.clearedSongs;

        for (song in getAllStorySongs())
        {
            if (!cleared.contains(song))
                cleared.push(song);
        }

        // Story progression flags from your global script.
        FlxG.save.data.unlockedV2 = true;
        FlxG.save.data.megaMortalMode = false;
        FlxG.save.data.correCorreMode = false;
        FlxG.save.data.hasMetPrisoner = true;
        FlxG.save.data.lastSeenStage = 2;
        FlxG.save.data.hasFinishedStory = true;

        FlxG.save.data.storyStage = 2;

        FlxG.save.flush();

        trace("[SaveChecker] All story songs completed.");
    }

    public static function validate():Array<String>
    {
        var errors:Array<String> = [];

        if (FlxG.save == null || FlxG.save.data == null)
        {
            errors.push("No save data is loaded.");
            return errors;
        }

        var data = FlxG.save.data;

        if (data.clearedSongs == null)
        {
            errors.push("clearedSongs is missing.");
            return errors;
        }

        if (!Std.isOfType(data.clearedSongs, Array))
        {
            errors.push("clearedSongs is not an array.");
            return errors;
        }

        var cleared:Array<String> = cast data.clearedSongs;

        // Check malformed entries and duplicate completions.
        var seen:Array<String> = [];

        for (song in cleared)
        {
            if (song == null || song.length == 0)
            {
                errors.push("clearedSongs contains an empty entry.");
                continue;
            }

            var normalized = song.toLowerCase();

            if (seen.contains(normalized))
                continue
            else
                seen.push(normalized);
        }

        // Check whether story flags agree with progression.
        var act1 = [
            "vash-a-morir",
            "paracetamol",
            "ups-me-caigo",
            "rent-due",
            "rumbeling"
        ];

        var act2 = [
            "powerscaling",
            "barnacles",
            "steamunlocked",
            "made-in-china",
            "flintstone"
        ];

        var act3 = ["pool-parti"];
        var act4 = ["mega-mortal-madness"];

        var act5 = [
            "i-am-back", "wordle", "fertility", "so-retro",
            "no-phone-zone", "chromosome", "daddatel",
            "try-and-trong", "aloha-aloha", "unheard",
            "go-to-eat",
            "pneumonoultramicroscopicsilicovolcanoconiosis",
            "carmaland-retake", "pop-a-corn", "spotting",
            "kaka", "ayuda-por-favor", "la-playa",
            "for-you-someday"
        ];

        if (data.unlockedV2 == true && !allCompleted(act1, cleared))
            errors.push("V2 is unlocked, but Act 1 is incomplete.");

        if (data.megaMortalMode == true &&
            (!allCompleted(act1, cleared) ||
             !allCompleted(act2, cleared) ||
             !allCompleted(act3, cleared) ||
             cleared.contains("mega-mortal-madness")))
        {
            errors.push("megaMortalMode conflicts with story progression.");
        }

        if (data.correCorreMode == true &&
            (!allCompleted(act1, cleared) ||
             !allCompleted(act2, cleared) ||
             !allCompleted(act3, cleared) ||
             !allCompleted(act4, cleared) ||
             !allCompleted(act5, cleared) ||
             cleared.contains("corre-corre-que-te-pillo")))
        {
            errors.push("correCorreMode conflicts with story progression.");
        }

        if (cleared.contains("corre-corre-que-te-pillo"))
        {
            if (data.hasFinishedStory != true)
                data.hasFinishedStory = true;

            if (data.unlockedV2 != true)
                errors.push("Final song beaten, but V2 is locked.");

            if (data.megaMortalMode == true)
                errors.push("Final song beaten, but megaMortalMode is enabled.");

            if (data.correCorreMode == true)
                errors.push("Final song beaten, but correCorreMode is enabled.");

            if (data.hasMetPrisoner != true)
                errors.push("Final song beaten, but hasMetPrisoner is false.");
        }

        // Check saved scores against completion status.
        var storySongs = getAllStorySongs();
        var metadata = FreeplaySonglist.get().songs;

        for (song in metadata)
        {
            var name:String = song.name.toLowerCase().split(" ").join("-");

            if (!storySongs.contains(name))
                continue;

            if (song.difficulties == null)
                continue;

            for (difficulty in song.difficulties)
            {
                var scoreData = FunkinSave.getSongHighscore(
                    song.name,
                    difficulty
                );

                if (scoreData == null || scoreData.score == null)
                    continue;

                if (scoreData.score > 0 && !cleared.contains(name))
                {
                    errors.push(
                        name + " has a score on " + difficulty +
                        " but is not marked completed."
                    );
                    FlxG.save.data.clearedSongs.push(name);
                    break;
                }
            }
        }

        return errors;
    }

    static function allCompleted(
        songs:Array<String>,
        cleared:Array<String>
    ):Bool
    {
        for (song in songs)
        {
            if (!cleared.contains(song))
                return false;
        }

        return true;
    }

    public static function printValidation():Bool
    {
        var errors = validate();

        if (errors.length == 0)
        {
            trace("[SaveChecker] No checked inconsistencies found.");
            return true;
        }

        trace("[SaveChecker] Found " + errors.length + " issue(s):");

        for (error in errors)
            trace(" - " + error);

        return false;
    }

    public static function startSaveKeys():Void
    {
        if (FlxG.save.data.clearedSongs == null || FlxG.save.data.clearedSongs == [])
            FlxG.save.data.clearedSongs = [
                "guater-game",
                "f-is-for-fevil",
                "infinete",
                "sunderwater",
                "catch-and-fish",
                "bubbletwister"
            ];

        if (FlxG.save.data.unlockedV2 == null)
            FlxG.save.data.unlockedV2 = false;

        if (FlxG.save.data.megaMortalMode == null)
            FlxG.save.data.megaMortalMode = false;

        if (FlxG.save.data.correCorreMode == null)
            FlxG.save.data.correCorreMode = false;

        if (FlxG.save.data.hasMetPrisoner == null)
            FlxG.save.data.hasMetPrisoner = false;

        if (FlxG.save.data.storyStage == null)
            FlxG.save.data.storyStage = 0;

        if (FlxG.save.data.lastSeenStage == null)
            FlxG.save.data.lastSeenStage = 0;

        if (FlxG.save.data.hasFinishedStory == null)
            FlxG.save.data.hasFinishedStory = false;

        FlxG.save.flush();
    }
}
