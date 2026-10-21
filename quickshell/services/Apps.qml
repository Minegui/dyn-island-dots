pragma Singleton
import "LauncherSearch.js" as Search
import Quickshell
import QtCore
import QtQuick

// Installed applications, favorites/recents persistence, search and launching.
Singleton {
    id: root

    // Keep arguments separate; foot is also the terminal in hypr/modules/binds.lua.
    property list<string> terminalCommand: ["foot", "-e"]

    readonly property var catalog: Search.prepareEntries(DesktopEntries.applications.values)
    readonly property var favoriteIds: Search.readIds(preferences.favorites)
    readonly property var recentIds: Search.readIds(preferences.recents)

    Settings {
        id: preferences
        location: Search.fileUrl(Quickshell.statePath("launcher.ini"))
        category: "Launcher"
        property string favorites: "[]"
        property string recents: "[]"
    }

    function search(query: string, favoritesOnly: bool): var {
        return Search.search(catalog, query, favoriteIds, recentIds, favoritesOnly);
    }

    function iconSource(icon: string): string {
        if (!icon)
            return "";
        return icon[0] === "/" ? Search.fileUrl(icon) : Quickshell.iconPath(icon, true);
    }

    function toggleFavorite(id: string): void {
        preferences.favorites = JSON.stringify(Search.toggleFavorite(favoriteIds, id));
        preferences.sync();
    }

    // Returns an empty string on success, otherwise a message fit to show the user.
    function launch(id: string): string {
        // Resolve again in case the application was removed while the menu was open.
        var entry = DesktopEntries.byId(id);
        var context = Search.launchContext(entry, terminalCommand);
        if (!context)
            return "Este aplicativo não está disponível para abrir.";
        try {
            Quickshell.execDetached(context);
            preferences.recents = JSON.stringify(Search.recordRecent(recentIds, id));
            preferences.sync();
        } catch (error) {
            console.warn("Launcher:", id, error);
            return "Não foi possível abrir o aplicativo.";
        }
        return "";
    }
}
