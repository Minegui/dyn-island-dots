import "../../services"
import "../../theme"
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Launcher UI: search box, result list and keyboard navigation. Which apps
// exist, favorites/recents and launching are handled by services/Apps.qml.
FocusScope {
    id: launcher

    property bool active: false
    property bool favoritesOnly: false
    property string errorMessage: ""
    readonly property var results: Apps.search(searchBar.text, favoritesOnly)
    readonly property var selectedApp: appList.currentIndex >= 0 && appList.currentIndex < results.length ? results[appList.currentIndex] : null

    signal closeRequested()

    enabled: active
    focus: active
    clip: true

    function focusSearch(): void {
        Qt.callLater(function () {
            if (launcher.active)
                searchBar.focusField();
        });
    }

    function selectIndex(index: int): void {
        if (!results.length) {
            appList.currentIndex = -1;
            return;
        }
        appList.currentIndex = Math.max(0, Math.min(results.length - 1, index));
        appList.positionViewAtIndex(appList.currentIndex, ListView.Contain);
    }

    function moveSelection(delta: int): void {
        if (results.length)
            selectIndex((Math.max(0, appList.currentIndex) + delta + results.length) % results.length);
    }

    function toggleFavorite(id: string): void {
        Apps.toggleFavorite(id);
        // Keep the same app selected when pinning changes the sort order.
        Qt.callLater(function () {
            for (var i = 0; i < launcher.results.length; i++) {
                if (launcher.results[i].id === id) {
                    launcher.selectIndex(i);
                    break;
                }
            }
            launcher.focusSearch();
        });
    }

    function launchApp(id: string): void {
        if (!active)
            return;
        var error = Apps.launch(id);
        if (error) {
            errorMessage = error;
            return;
        }
        closeRequested();
    }

    function handleKey(event): void {
        if (!active || searchBar.composing)
            return;
        var control = (event.modifiers & Qt.ControlModifier) !== 0;
        if (event.key === Qt.Key_Escape) {
            closeRequested();
        } else if (event.key === Qt.Key_Down || (event.key === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier))) {
            moveSelection(1);
        } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && (event.modifiers & Qt.ShiftModifier))) {
            moveSelection(-1);
        } else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp) {
            var page = Math.max(1, Math.floor(appList.height / 64));
            selectIndex(appList.currentIndex + (event.key === Qt.Key_PageDown ? page : -page));
        } else if (control && event.key === Qt.Key_Home) {
            selectIndex(0);
        } else if (control && event.key === Qt.Key_End) {
            selectIndex(results.length - 1);
        } else if (control && (event.key === Qt.Key_1 || event.key === Qt.Key_2)) {
            favoritesOnly = event.key === Qt.Key_2;
            focusSearch();
        } else if (control && event.key === Qt.Key_F) {
            focusSearch();
            searchBar.selectAll();
        } else if (control && event.key === Qt.Key_D) {
            if (selectedApp && !event.isAutoRepeat)
                toggleFavorite(selectedApp.id);
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (selectedApp && !event.isAutoRepeat)
                launchApp(selectedApp.id);
        } else {
            return;
        }
        event.accepted = true;
    }

    Keys.onPressed: event => handleKey(event)

    onActiveChanged: {
        if (active) {
            searchBar.clear();
            favoritesOnly = false;
            errorMessage = "";
            selectIndex(0);
            focusSearch();
        }
    }

    onResultsChanged: {
        if (appList) {
            appList.currentIndex = results.length ? 0 : -1;
            appList.positionViewAtBeginning();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        SearchBar {
            id: searchBar
            Layout.fillWidth: true
            onKeyPressed: event => launcher.handleKey(event)
            onTextChanged: launcher.errorMessage = ""
            onCleared: launcher.focusSearch()
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0

            ListView {
                id: appList
                anchors.fill: parent
                clip: true
                model: launcher.results
                spacing: 4
                boundsBehavior: Flickable.StopAtBounds
                keyNavigationEnabled: false
                highlightMoveDuration: 0
                currentIndex: count ? 0 : -1
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }

                delegate: AppRow {
                    favorite: Apps.favoriteIds.indexOf(modelData.id) !== -1
                    onLaunchRequested: appId => launcher.launchApp(appId)
                    onFavoriteToggled: appId => launcher.toggleFavorite(appId)
                }
            }

            EmptyState {
                anchors.centerIn: parent
                width: parent.width
                visible: launcher.results.length === 0
                title: launcher.favoritesOnly && !searchBar.text.length ? "Nenhum favorito ainda" : "Nenhum aplicativo encontrado"
                hint: launcher.favoritesOnly && !searchBar.text.length ? "Use a estrela ou Ctrl+D para favoritar." : "Tente outro nome ou uma palavra-chave."
            }
        }

        Text {
            Layout.fillWidth: true
            visible: launcher.errorMessage.length > 0
            text: launcher.errorMessage
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            color: Colors.colBrightRed
            font.family: Fonts.sans
            font.pixelSize: 12
        }
    }
}
