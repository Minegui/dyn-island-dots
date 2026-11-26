import qs.services
import qs.theme
import qs.modules.launcher
import QtQuick
import QtQuick.Layouts
import Qt.labs.folderlistmodel

// Wallpaper picker: a horizontal carousel whose selected item is always centered
// and larger than the rest. The list comes from services/Wallpapers.qml, which
// also applies the choice through awww.
FocusScope {
    id: view

    property bool active: false

    readonly property real thumbSmall: 168
    readonly property real thumbBig: 264
    readonly property real thumbGap: 16
    readonly property int count: Wallpapers.count

    property int currentIndex: -1
    // Fractional index shown in the middle of the stage; animated towards currentIndex.
    property real position: 0
    property real wheelRemainder: 0

    readonly property string selectedTitle: {
        view.count; // re-evaluate when the folder content changes
        return Wallpapers.nameAt(view.currentIndex);
    }

    signal closeRequested()

    enabled: active
    focus: active
    clip: true

    function takeFocus(): void {
        Qt.callLater(function () {
            if (view.active)
                view.forceActiveFocus(Qt.OtherFocusReason);
        });
    }

    function wrapIndex(index: int): int {
        return ((index % count) + count) % count;
    }

    function select(index: int, animate: bool): void {
        slide.stop();
        if (!count || index < 0) {
            currentIndex = -1;
            position = 0;
            return;
        }
        var wrapped = wrapIndex(index);
        if (wrapped !== currentIndex)
            Wallpapers.clearError();
        currentIndex = wrapped;

        if (animate) {
            slide.to = wrapped;
            slide.start();
        } else {
            position = wrapped;
        }
    }

    function move(delta: int): void {
        if (!count)
            return;
        var baseIndex = currentIndex < 0 ? 0 : currentIndex;
        var nextIndex = wrapIndex(baseIndex + delta);

        // Quanto falta para a animação atual chegar ao destino (ou 0 se estiver parada)
        var remaining = slide.running ? (slide.to - view.position) : 0;
        var startPos = slide.running ? view.position : baseIndex;
        var targetPos = startPos + remaining + delta;

        slide.stop();
        if (nextIndex !== currentIndex)
            Wallpapers.clearError();
        currentIndex = nextIndex;
        view.position = startPos;
        slide.to = targetPos;
        slide.start();
    }

    // Start on the wallpaper that was applied last, or the first one.
    function resetSelection(): void {
        var last = Wallpapers.indexOfPath(Wallpapers.lastPath);
        select(last >= 0 ? last : 0, false);
    }

    function applySelected(): void {
        if (!active || currentIndex < 0 || Wallpapers.busy)
            return;
        Wallpapers.apply(Wallpapers.pathAt(currentIndex));
    }

    function activateIndex(index: int): void {
        if (index === currentIndex)
            applySelected();
        else
            select(index, true);
    }

    function handleKey(event): void {
        if (!active)
            return;
        var shift = (event.modifiers & Qt.ShiftModifier) !== 0;
        var blocked = (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) !== 0;
        if (event.key === Qt.Key_Escape) {
            closeRequested();
        } else if (blocked) {
            return;
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || (event.key === Qt.Key_Tab && !shift)) {
            move(1);
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_H || event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && shift)) {
            move(-1);
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (!event.isAutoRepeat)
                applySelected();
        } else {
            return;
        }
        event.accepted = true;
    }

    Keys.onPressed: event => handleKey(event)

    onActiveChanged: {
        if (active) {
            Wallpapers.clearError();
            Wallpapers.rescan();
            wheelRemainder = 0;
            resetSelection();
            takeFocus();
        }
    }

    onCountChanged: {
        if (!count) {
            select(-1, false);
        } else if (currentIndex < 0) {
            resetSelection();
        } else if (currentIndex >= count) {
            select(count - 1, false);
        }
    }

    NumberAnimation {
        id: slide
        target: view
        property: "position"
        duration: 220
        easing.type: Easing.OutCubic
        onStopped: {
            if (view.count > 0)
                view.position = view.wrapIndex(view.position);
        }
    }

    Connections {
        target: Wallpapers

        function onApplied(path) {
            if (view.active)
                view.closeRequested();
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 8

        Item {
            id: stage
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            clip: true

            Repeater {
                model: Wallpapers.available ? Wallpapers.model : 0

                delegate: WallpaperThumb {
                    required property int index
                    required property string fileBaseName
                    required property url fileUrl

                    slot: index
                    position: view.position
                    centerX: stage.width / 2
                    centerY: stage.height / 2
                    smallWidth: view.thumbSmall
                    bigWidth: view.thumbBig
                    gap: view.thumbGap
                    title: fileBaseName
                    source: fileUrl
                    onClicked: view.activateIndex(index)
                }
            }

            // Wheel and touchpad: one step per notch, forward when the delta is negative.
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: event => {
                    var delta = Math.abs(event.angleDelta.x) > Math.abs(event.angleDelta.y) ? event.angleDelta.x : event.angleDelta.y;
                    view.wheelRemainder += delta;
                    var steps = Math.trunc(view.wheelRemainder / 120);
                    if (steps !== 0) {
                        view.wheelRemainder -= steps * 120;
                        view.move(-steps);
                    }
                }
            }

            EmptyState {
                anchors.centerIn: parent
                width: parent.width - 32
                visible: view.count === 0 && (!Wallpapers.available || Wallpapers.model.status !== FolderListModel.Loading)
                title: "Nenhum wallpaper encontrado"
                hint: "Coloque imagens (jpg, png, webp…) em " + Wallpapers.directoryPath
            }
        }

        Text {
            Layout.fillWidth: true
            visible: view.count > 0
            text: view.selectedTitle
            textFormat: Text.PlainText
            elide: Text.ElideMiddle
            horizontalAlignment: Text.AlignHCenter
            color: Colors.colFg0
            font.family: Fonts.sans
            font.pixelSize: 14
            font.weight: 600
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                visible: view.count > 0
                text: (view.currentIndex + 1) + " / " + view.count
                color: Colors.colFg4
                font.family: Fonts.sans
                font.pixelSize: 11
            }

            Text {
                visible: false
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: Wallpapers.errorMessage.length > 0 ? Wallpapers.errorMessage : "← → navegar   Enter aplicar   Esc fechar"
                color: Wallpapers.errorMessage.length > 0 ? Colors.colBrightRed : Colors.colFg4
                font.family: Fonts.sans
                font.pixelSize: 11
            }
        }
    }
}
