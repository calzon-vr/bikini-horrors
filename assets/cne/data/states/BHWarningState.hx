import funkin.backend.MusicBeatState;
import funkin.backend.assets.ModsFolder;
import PackManager;
import SongJsonMerger;

var tcardsParser:TcardsParser;
var script = importScript("data/scripts/in-state-cutscene");

function create() {
    script.call("startVideo", ["warning_bh", () -> {
        MusicBeatState.skipTransOut = true;
        FlxG.switchState(new ModState("BHTitleState"));
    }, "mp4"]);
}

function postCreate(){
    var modPath = ModsFolder.modsPath + ModsFolder.currentModFolder;

    PackManager.loadPacks(modPath + "/packs");
    var tCards:Map<String,Variant> = SongJsonMerger.load(modPath, FlxG.save.data.packList, "data/config/tcards.json");
    var songDescs:Map<String,Variant> = SongJsonMerger.load(modPath, FlxG.save.data.packList, "data/config/pauseDesc.json");
    FlxG.save.data.loadedTcards = tCards;
    FlxG.save.data.loadedSongDescs = songDescs;
    FlxG.save.flush();

    trace(songDescs);
}