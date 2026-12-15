import haxe.Json;
import sys.FileSystem;
import sys.io.File;

/*
In summary, we first parse the bundles in base Bikini Horrors, building them as we go, creating them.
Later, when parsing packs, it will add new bundles as needed and add new songs into already exising bundles
(If the ID is the same ofc) as to be able to have bundles modify base BH.
*/

class BundleLoader{
    public static function loadBundles(baseModFolder:String, packs):Map<String, Dynamic>{
        var bundles:Map<String, Dynamic> = [];

        //First we parse the base mod folder
        var basePath:String = baseModFolder + "/data/config/bundles.json";

        if (FileSystem.exists(basePath)) {
            loadText(File.getContent(basePath), basePath, bundles);
        }

        //Then we parse packs
        for (pack in packs) {
            if (pack == null) continue;

            var path:String = Std.string(pack.folder) + "/data/config/bundles.json";

            if (FileSystem.exists(path)) {
                try {
                    loadText(File.getContent(path), path, bundles);
                } catch (e:Dynamic) {
                    trace("[BundleLoader] Failed to read " + path + ": " + Std.string(e));
                }
            }
        }

        return bundles;
    }

    static function loadText(text:String, source:String, bundles:Map<String, Dynamic>):Void{
        if (text == null || text.length == 0) return;

        var parsed:Dynamic;
        try {
            parsed = Json.parse(text);
        } catch (e:Dynamic) {
            trace("[BundleLoader] Invalid JSON at " + source + ": " + Std.string(e));
            return;
        }

        for (bundleName in Reflect.fields(parsed)) {
            var bundleObj:Dynamic = Reflect.field(parsed, bundleName);
            if (bundleObj == null) continue;

            var rawSongs:Dynamic = Reflect.field(bundleObj, "songs");
            var shopkeeperName:String = Reflect.field(bundleObj, "shopkeeper");

            var parsedSongs:Array<String> = [];
            if (rawSongs != null && Std.isOfType(rawSongs, Array)) {
                for (songName in (rawSongs : Array<Dynamic>)) {
                    var songId:String = toSongId(Std.string(songName));
                    if (songId != "" && !parsedSongs.contains(songId)) {
                        parsedSongs.push(songId);
                    }
                }
            }

            //If the bundle doesn't exist yet, we create it
            if (!bundles.exists(bundleName)) {
                bundles.set(bundleName, {songs: [], shopkeeper: shopkeeperName});
            }

            var targetBundle = bundles.get(bundleName);
            
            //To avoid duplicates across multiple bundle declarations that've got the same name
            for (s in parsedSongs) {
                if (!targetBundle.songs.contains(s)) {
                    targetBundle.songs.push(s);
                }
            }

            if (shopkeeperName != null) {
                targetBundle.shopkeeper = shopkeeperName;
            }
        }
    }

    static function toSongId(name:String):String
    {
        return name.toLowerCase().split(" ").join("-");
    }
}