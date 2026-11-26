pragma Singleton
import "LauncherSearch.js" as Search
import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel
import QtCore
import QtQuick

// Wallpaper library: lists the images in `directory`, applies one through awww
// and remembers the last one applied so the picker can open on it.
Singleton {
    id: root

    // Folder that is scanned (not recursively). Point this somewhere else if
    // your wallpapers live outside ~/Pictures/Wallpapers.
    property url directory: StandardPaths.writableLocation(StandardPaths.PicturesLocation) + "/Wallpapers"

    // Extra arguments for `awww img`, e.g. ["--transition-type", "grow", "--transition-duration", "1"].
    property var imgArguments: ["--transition-fps", "60", "--transition-step", "255", "--transition-type", "random"]

    readonly property var extensions: ["jpg", "jpeg", "png", "webp", "bmp", "gif"]
    readonly property var model: folderModel
    // FolderListModel does not fail on a missing folder: it either keeps listing
    // the process's working directory or reports the requested path with status
    // Null. `available` is true only when it really loaded `directory`.
    readonly property bool available: {
        folderModel.status;
        folderModel.folder;
        return isUsable();
    }
    readonly property int count: {
        folderModel.status;
        return isUsable() ? folderModel.count : 0;
    }
    readonly property string directoryPath: normalizeUrl(directory).replace(/^file:\/\//, "")
    readonly property string lastPath: preferences.last
    readonly property bool busy: applier.running
    property string errorMessage: ""

    signal applied(string path)
    signal failed()

    // Set while an `awww img` call is in flight.
    property string pendingPath: ""

    FolderListModel {
        id: folderModel
        folder: root.directory
        // Match both cases explicitly: name filters are not reliably case-insensitive.
        nameFilters: root.extensions.reduce(function (list, ext) {
            return list.concat(["*." + ext, "*." + ext.toUpperCase()]);
        }, [])
        showDirs: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name
    }

    Settings {
        id: preferences
        location: Search.fileUrl(Quickshell.statePath("wallpaper.ini"))
        category: "Wallpaper"
        property string last: ""
    }

    Process {
        id: applier
        // `exited` fires first on a normal exit; `running` dropping to false
        // without it means the program never started (e.g. awww not installed).
        onExited: (exitCode, exitStatus) => root.finish(exitCode === 0)
        onRunningChanged: {
            if (!running)
                root.finish(false);
        }
    }

    function normalizeUrl(url): string {
        var text = String(url);
        try {
            text = decodeURIComponent(text);
        } catch (error) {}
        return text.replace(/\/+$/, "");
    }

    function isUsable(): bool {
        return folderModel.status !== FolderListModel.Null && normalizeUrl(folderModel.folder) === normalizeUrl(directory);
    }

    // Try again after the folder was created while the shell was running.
    // Assigning the folder it already holds is ignored, so detour through "/".
    function rescan(): void {
        if (isUsable())
            return;
        folderModel.folder = "file:///";
        folderModel.folder = directory;
    }

    function pathAt(index: int): string {
        return index >= 0 && index < count ? String(folderModel.get(index, "filePath")) : "";
    }

    function nameAt(index: int): string {
        return index >= 0 && index < count ? String(folderModel.get(index, "fileBaseName")) : "";
    }

    function indexOfPath(path: string): int {
        if (!path)
            return -1;
        for (var i = 0; i < count; i++) {
            if (pathAt(i) === path)
                return i;
        }
        return -1;
    }

    function clearError(): void {
        errorMessage = "";
    }

    // Result arrives through `applied` or `failed`; `errorMessage` holds the reason.
    function apply(path: string): void {
        if (!path || applier.running)
            return;
        errorMessage = "";
        pendingPath = path;
        // Arguments stay separate: the path is never parsed by a shell.
        var command = ["awww", "img"];
        for (var i = 0; i < imgArguments.length; i++)
            command.push(String(imgArguments[i]));
        command.push(path);
        applier.command = command;
        applier.running = true;
    }

    function finish(ok: bool): void {
        if (pendingPath === "")
            return;
        var path = pendingPath;
        pendingPath = "";
        if (ok) {
            preferences.last = path;
            preferences.sync();
            applied(path);
        } else {
            errorMessage = "Não foi possível trocar o wallpaper. O awww-daemon está rodando?";
            failed();
        }
    }
}
