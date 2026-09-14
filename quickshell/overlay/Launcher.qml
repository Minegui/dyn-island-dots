import "../theme"
import "LauncherSearch.js" as Search
import Quickshell
import QtCore
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

FocusScope {
    id: launcher

    property bool active: false
    // Keep arguments separate; foot is also the terminal in hypr/modules/binds.lua.
    property list<string> terminalCommand: ["foot", "-e"]
    property bool favoritesOnly: false
    property string errorMessage: ""
    readonly property bool hasSymbolFont: Qt.fontFamilies().indexOf("Material Symbols Rounded") !== -1
    readonly property var catalog: Search.prepareEntries(DesktopEntries.applications.values)
    readonly property var favoriteIds: Search.readIds(preferences.favorites)
    readonly property var recentIds: Search.readIds(preferences.recents)
    readonly property var results: Search.search(catalog, searchField.text, favoriteIds, recentIds, favoritesOnly)
    readonly property var selectedApp: appList.currentIndex >= 0 && appList.currentIndex < results.length ? results[appList.currentIndex] : null

    signal closeRequested()

    enabled: active
    focus: active
    clip: true

    Settings {
        id: preferences
        location: Search.fileUrl(Quickshell.statePath("launcher.ini"))
        category: "Launcher"
        property string favorites: "[]"
        property string recents: "[]"
    }

    function focusSearch(): void {
        Qt.callLater(function () {
            if (launcher.active)
                searchField.forceActiveFocus(Qt.OtherFocusReason);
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
        preferences.favorites = JSON.stringify(Search.toggleFavorite(favoriteIds, id));
        preferences.sync();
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
        // Resolve again in case the application was removed while the menu was open.
        var entry = DesktopEntries.byId(id);
        var context = Search.launchContext(entry, terminalCommand);
        if (!context) {
            errorMessage = "Este aplicativo não está disponível para abrir.";
            return;
        }
        try {
            Quickshell.execDetached(context);
            preferences.recents = JSON.stringify(Search.recordRecent(recentIds, id));
            preferences.sync();
            closeRequested();
        } catch (error) {
            errorMessage = "Não foi possível abrir o aplicativo.";
            console.warn("Launcher:", id, error);
        }
    }

    function handleKey(event): void {
        if (!active || searchField.inputMethodComposing)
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
            searchField.selectAll();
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
            searchField.clear();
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

    component IconButton: ToolButton {
        id: button
        property string accessibleLabel
        property string fallbackText: "×"
        implicitWidth: 34
        implicitHeight: 34
        focusPolicy: Qt.NoFocus
        Accessible.name: accessibleLabel
        ToolTip.visible: hovered
        ToolTip.text: accessibleLabel
        ToolTip.delay: 600
        contentItem: Text {
            text: launcher.hasSymbolFont ? button.text : button.fallbackText
            color: button.checked ? Colors.colBrightYellow : Colors.colFg3
            font.family: launcher.hasSymbolFont ? "Material Symbols Rounded" : "Sans Serif"
            font.pixelSize: 21
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 10
            color: button.hovered || button.down ? Colors.colBg2 : "transparent"
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                Layout.fillWidth: true
                text: "Aplicativos"
                color: Colors.colFg0
                font.family: "SF Pro Display"
                font.pixelSize: 22
                font.weight: 700
                elide: Text.ElideRight
            }

            Text {
                text: launcher.results.length
                color: Colors.colFg4
                font.family: "SF Pro Display"
                font.pixelSize: 13
            }

            IconButton {
                text: "close"
                accessibleLabel: "Fechar (Esc)"
                onClicked: launcher.closeRequested()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 46
            radius: 16
            color: Colors.colBg0
            border.width: 1
            border.color: searchField.activeFocus ? Colors.colBrightBlue : Colors.colBg2

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 13
                anchors.rightMargin: 6
                spacing: 8

                Text {
                    text: launcher.hasSymbolFont ? "search" : "⌕"
                    color: Colors.colBrightBlue
                    font.family: launcher.hasSymbolFont ? "Material Symbols Rounded" : "Sans Serif"
                    font.pixelSize: 22
                }

                TextField {
                    id: searchField
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    padding: 0
                    focus: true
                    selectByMouse: true
                    placeholderText: "Buscar aplicativos…"
                    placeholderTextColor: Colors.colFg4
                    color: Colors.colFg0
                    selectionColor: Colors.colBrightBlue
                    selectedTextColor: Colors.colBg0_h
                    font.family: "SF Pro Display"
                    font.pixelSize: 15
                    background: Item {}
                    Accessible.name: "Buscar aplicativos"
                    Keys.priority: Keys.BeforeItem
                    Keys.onPressed: event => launcher.handleKey(event)
                    onTextChanged: launcher.errorMessage = ""
                }

                IconButton {
                    visible: searchField.text.length > 0
                    text: "backspace"
                    accessibleLabel: "Limpar busca"
                    onClicked: {
                        searchField.clear();
                        launcher.focusSearch();
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: ["Todos", "Favoritos"]
                delegate: Button {
                    id: filterButton
                    required property int index
                    required property string modelData
                    readonly property bool selected: launcher.favoritesOnly === (index === 1)
                    implicitHeight: 30
                    implicitWidth: label.implicitWidth + 24
                    focusPolicy: Qt.NoFocus
                    Accessible.name: modelData
                    Accessible.checkable: true
                    Accessible.checked: selected
                    ToolTip.visible: hovered
                    ToolTip.text: index === 0 ? "Todos (Ctrl+1)" : "Favoritos (Ctrl+2)"
                    ToolTip.delay: 600
                    contentItem: Text {
                        id: label
                        text: filterButton.modelData
                        font.family: "SF Pro Display"
                        font.pixelSize: 12
                        font.weight: 600
                        color: filterButton.selected ? Colors.colBg0_h : Colors.colFg3
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 15
                        color: filterButton.selected ? Colors.colBrightBlue : filterButton.hovered ? Colors.colBg2 : Colors.colBg1
                    }
                    onClicked: {
                        launcher.favoritesOnly = index === 1;
                        launcher.focusSearch();
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: "★ favoritos · recentes primeiro"
                visible: launcher.width >= 480 && !searchField.text.length
                color: Colors.colFg4
                font.family: "SF Pro Display"
                font.pixelSize: 11
                elide: Text.ElideRight
            }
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

                delegate: Rectangle {
                    id: appRow
                    required property var modelData
                    required property int index
                    readonly property bool selected: ListView.isCurrentItem
                    readonly property bool favorite: launcher.favoriteIds.indexOf(modelData.id) !== -1
                    width: Math.max(0, ListView.view.width - 12)
                    height: 60
                    radius: 15
                    color: selected ? Colors.colBg1 : rowMouse.containsMouse ? Colors.colBg0 : "transparent"
                    border.width: 1
                    border.color: selected ? Colors.colBrightBlue : "transparent"

                    Accessible.role: Accessible.ListItem
                    Accessible.name: modelData.name
                    Accessible.description: modelData.description
                    Accessible.selected: selected
                    Accessible.onPressAction: launcher.launchApp(modelData.id)

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        // Hover styling does not overwrite keyboard selection.
                        onClicked: launcher.launchApp(appRow.modelData.id)
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 8
                        spacing: 12

                        Item {
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36

                            Image {
                                id: appIcon
                                anchors.fill: parent
                                source: !appRow.modelData.icon ? "" : appRow.modelData.icon[0] === "/" ? Search.fileUrl(appRow.modelData.icon) : Quickshell.iconPath(appRow.modelData.icon, true)
                                sourceSize.width: 36
                                sourceSize.height: 36
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                visible: status === Image.Ready
                            }

                            Rectangle {
                                anchors.fill: parent
                                visible: appIcon.status !== Image.Ready
                                radius: 10
                                color: Colors.colBg2
                                Text {
                                    anchors.centerIn: parent
                                    text: appRow.modelData.name.charAt(0).toUpperCase()
                                    textFormat: Text.PlainText
                                    color: Colors.colFg0
                                    font.family: "SF Pro Display"
                                    font.pixelSize: 18
                                    font.weight: 700
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                text: appRow.modelData.name
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Colors.colFg0
                                font.family: "SF Pro Display"
                                font.pixelSize: 14
                                font.weight: 600
                            }

                            Text {
                                Layout.fillWidth: true
                                text: appRow.modelData.description
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Colors.colFg4
                                font.family: "SF Pro Display"
                                font.pixelSize: 11
                            }
                        }

                        IconButton {
                            text: "star"
                            fallbackText: appRow.favorite ? "★" : "☆"
                            checked: appRow.favorite
                            accessibleLabel: (appRow.favorite ? "Remover dos favoritos: " : "Favoritar: ") + appRow.modelData.name
                            onClicked: launcher.toggleFavorite(appRow.modelData.id)
                        }
                    }
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                width: parent.width
                visible: launcher.results.length === 0
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: launcher.favoritesOnly && !searchField.text.length ? "Nenhum favorito ainda" : "Nenhum aplicativo encontrado"
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    color: Colors.colFg1
                    font.family: "SF Pro Display"
                    font.pixelSize: 16
                    font.weight: 600
                }
                Text {
                    Layout.fillWidth: true
                    text: launcher.favoritesOnly && !searchField.text.length ? "Use a estrela ou Ctrl+D para favoritar." : "Tente outro nome ou uma palavra-chave."
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    color: Colors.colFg4
                    font.family: "SF Pro Display"
                    font.pixelSize: 12
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: launcher.errorMessage.length > 0
            text: launcher.errorMessage
            textFormat: Text.PlainText
            wrapMode: Text.WordWrap
            color: Colors.colBrightRed
            font.family: "SF Pro Display"
            font.pixelSize: 12
        }

        Text {
            Layout.fillWidth: true
            text: launcher.width >= 480 ? "↑ ↓ navegar    Enter abrir    Ctrl+D favoritar    Esc fechar" : "↑ ↓ navegar · Enter abrir · Esc fechar"
            color: Colors.colFg4
            font.family: "SF Pro Display"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }
    }
}
