pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    property string preferredPlayer: "spotify"
    readonly property var players: Mpris.players.values

    function isPreferredPlayer(player) {
        if (!player || !preferredPlayer)
            return false

        const preferred = preferredPlayer.toLowerCase()

        const dbusName = (player.dbusName || "").toLowerCase()
        const identity = (player.identity || "").toLowerCase()
        const desktopEntry = (player.desktopEntry || "").toLowerCase()

        return dbusName.includes(
            "org.mpris.mediaplayer2." + preferred
        ) || identity === preferred
          || desktopEntry === preferred
    }

    function selectActivePlayer() {
        const available = players

        if (!available || available.length === 0)
            return null

        const preferred = available.find(
            player => isPreferredPlayer(player)
        )

        if (preferred)
            return preferred

        const playing = available.find(
            player => player.isPlaying
        )

        if (playing)
            return playing

        return available[0]
    }

    function formatTime(time) {
        const totalSeconds = Math.floor(time)

        const minutes = Math.floor(totalSeconds / 60)
        const seconds = totalSeconds % 60

        return minutes + ":" + seconds.toString().padStart(2, "0")
    }

    readonly property var activePlayer: selectActivePlayer()
    readonly property bool hasPlayer: activePlayer !== null

    readonly property bool isPlaying: activePlayer ? activePlayer.isPlaying : false
    readonly property bool hasTrack: activePlayer !== null && activePlayer.trackTitle !== ""

    readonly property bool shuffled: (activePlayer && activePlayer.shuffleSupported) ? activePlayer.shuffle : false

    readonly property string trackTitle: activePlayer ? activePlayer.trackTitle : "Desconhecido"
    readonly property string trackArtist: activePlayer ? activePlayer.trackArtist : "Artista Desconhecido"
    readonly property string trackAlbum: activePlayer ? activePlayer.trackAlbum : "Album Desconhecido"
    readonly property string trackArtUrl: activePlayer ? activePlayer.trackArtUrl : ""

    readonly property real positionRaw: activePlayer ? activePlayer.position : 0
    readonly property real lengthRaw: activePlayer ? activePlayer.length : 0

    readonly property string position: formatTime(currentPosition)
    readonly property string length: formatTime(lengthRaw)

    property real currentPosition: positionRaw

    readonly property real progress: lengthRaw > 0
        ? Math.min(1, Math.max(0, currentPosition / lengthRaw))
        : 0

    readonly property var loopState: activePlayer ? activePlayer.loopState : 0

    function togglePlaying() {
        if (activePlayer && activePlayer.canTogglePlaying)
            activePlayer.togglePlaying()
    }
    function play() {
        if (activePlayer && activePlayer.canPlay)
            activePlayer.play()
    }
    function pause() {
        if (activePlayer && activePlayer.canPause)
            activePlayer.pause()
    }
    function next() {
        if (activePlayer && activePlayer.canGoNext)
            activePlayer.next()
    }
    function previous() {
        if (activePlayer && activePlayer.canGoPrevious)
            activePlayer.previous()
    }
    function seek(offset) {
        if (activePlayer && activePlayer.canSeek)
            activePlayer.seek(offset)
    }
    function seekToRatio(ratio) {
        if (activePlayer && activePlayer.canSeek) {
            const clamped = Math.max(0, Math.min(1, ratio))
            activePlayer.position = clamped * activePlayer.length
        }
    }
    function toggleShuffle() {
        if (activePlayer && activePlayer.shuffleSupported)
            activePlayer.shuffle = !activePlayer.shuffle;
    }
    function loopCycle() {
        if (activePlayer && activePlayer.loopSupported)
            if (activePlayer.loopState < 2 ) {
                activePlayer.loopState = activePlayer.loopState + 1;
            } else {
                activePlayer.loopState = 0
            }
    }

    Timer {
        id: positionTimer

        interval: 1000
        repeat: true
        running: root.isPlaying && root.hasPlayer

        onTriggered: {
            root.currentPosition += 1

            if (root.lengthRaw > 0 && root.currentPosition > root.lengthRaw)
                root.currentPosition = root.lengthRaw
        }
    }

    onPositionRawChanged: {
        currentPosition = positionRaw
    }
}
