// Pure helpers shared by the QML launcher and its Node regression tests.
function normalize(value) {
    return String(value || "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase().trim();
}

function readIds(json) {
    try {
        var ids = JSON.parse(json);
        return Array.isArray(ids) ? ids.filter(function (id, index) {
            return typeof id === "string" && id.length > 0 && ids.indexOf(id) === index;
        }) : [];
    } catch (error) {
        return [];
    }
}

function prepareEntries(entries) {
    var seen = Object.create(null);
    var result = [];
    for (var i = 0; i < entries.length; i++) {
        var entry = entries[i];
        if (!entry || !entry.id || entry.noDisplay || seen[entry.id])
            continue;
        seen[entry.id] = true;
        var name = entry.name || entry.id;
        result.push({
            id: entry.id,
            name: name,
            icon: entry.icon || "",
            description: entry.genericName || entry.comment || entry.id,
            normalizedName: normalize(name),
            searchText: normalize([name, entry.genericName || "", entry.comment || "",
                Array.prototype.join.call(entry.keywords || [], " "), entry.id].join(" "))
        });
    }
    return result;
}

function tokenScore(app, token) {
    var name = app.normalizedName;
    if (name === token)
        return 120;
    if (name.indexOf(token) === 0)
        return 100;
    if (name.indexOf(token) !== -1)
        return 80;
    if (app.searchText.indexOf(token) !== -1)
        return 50;

    // Subsequence matching lets "ffx" find Firefox; all query tokens must match.
    var cursor = 0;
    var first = -1;
    for (var i = 0; i < token.length; i++) {
        var position = name.indexOf(token[i], cursor);
        if (position === -1)
            return -1;
        if (first === -1)
            first = position;
        cursor = position + 1;
    }
    return Math.max(1, 30 - (cursor - first - token.length));
}

function search(entries, query, favorites, recents, favoritesOnly) {
    var normalized = normalize(query);
    var tokens = normalized ? normalized.split(/\s+/) : [];
    var matches = [];
    entries.forEach(function (app) {
        var favorite = favorites.indexOf(app.id) !== -1;
        if (favoritesOnly && !favorite)
            return;
        var score = app.normalizedName === normalized ? 200 : 0;
        for (var i = 0; i < tokens.length; i++) {
            var part = tokenScore(app, tokens[i]);
            if (part < 0)
                return;
            score += part;
        }
        var recent = recents.indexOf(app.id);
        matches.push({app: app, score: score, favorite: favorite,
            recent: recent === -1 ? recents.length : recent});
    });
    matches.sort(function (a, b) {
        return b.score - a.score || Number(b.favorite) - Number(a.favorite)
            || a.recent - b.recent || a.app.name.localeCompare(b.app.name)
            || a.app.id.localeCompare(b.app.id);
    });
    return matches.map(function (match) { return match.app; });
}

function toggleFavorite(ids, id) {
    return ids.indexOf(id) === -1 ? ids.concat([id]) : ids.filter(function (value) { return value !== id; });
}

function recordRecent(ids, id) {
    return [id].concat(ids.filter(function (value) { return value !== id; })).slice(0, 20);
}

function fileUrl(path) {
    return "file://" + path.split("/").map(encodeURIComponent).join("/");
}

function launchContext(entry, terminalCommand) {
    if (!entry || !entry.command || !entry.command.length)
        return null;
    var command = Array.prototype.slice.call(entry.command);
    if (entry.runInTerminal) {
        if (!terminalCommand || !terminalCommand.length)
            return null;
        command = Array.prototype.slice.call(terminalCommand).concat(command);
    }
    // Never split Exec strings or interpolate application metadata into a shell.
    return {command: command, workingDirectory: entry.workingDirectory || ""};
}
