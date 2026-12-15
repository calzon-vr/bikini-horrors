function postUpdate(elapsed:Float) {
    for (i in 0...strumLines.members.length) {
        var line = strumLines.members[i];
        if (line == null || line.notes == null) continue;

        for (note in line.notes.members) {
            if (note == null) continue;

            var receptor = line.members[note.strumID];

            if (receptor != null) {
                note.alpha = receptor.alpha;
            }
        }
    }
}