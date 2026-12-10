pragma Singleton

import qs.services
import QtQuick
import Quickshell

Singleton {
    id: root

    property var lines: []
    readonly property bool hasLyrics: lines.length > 0
    property bool loading: false
    property string statusMessage: ""
    property var activeXhr: null

    property int currentIndex: -1

    Timer {
        interval: 100
        repeat: true
        running: root.hasLyrics && Media.isPlaying
        onTriggered: {
            if (!Media.activePlayer) return;
            const pos = Media.activePlayer.position;
            let idx = -1;
            for (let i = 0; i < root.lines.length; i++) {
                if (pos >= root.lines[i].time) idx = i;
                else break;
            }
            if (root.currentIndex !== idx) {
                root.currentIndex = idx;
            }
        }
    }

    readonly property string trackKey: `${Media.trackArtist}|${Media.trackTitle}`
    onTrackKeyChanged: {
        lines = [];
        statusMessage = "";
        if (activeXhr) {
            activeXhr.abort();
            activeXhr = null;
        }
        if (Media.hasPlayer && Media.trackTitle !== "" && Media.trackArtist !== "Artista Desconhecido") {
            debounceTimer.restart();
        } else {
            debounceTimer.stop();
        }
    }

    Timer {
        id: debounceTimer
        interval: 350
        onTriggered: root.fetchLyrics()
    }

    function fetchLyrics() {
        loading = true;
        statusMessage = "Buscando letras...";

        const xhr = new XMLHttpRequest();
        activeXhr = xhr;

        const params = [
            "track_name=" + encodeURIComponent(Media.trackTitle),
            "artist_name=" + encodeURIComponent(Media.trackArtist)
        ].join("&");

        const url = "https://lrclib.net/api/get?" + params;
        console.log("[Lyrics] Buscando:", url);

        xhr.open("GET", url);
        xhr.setRequestHeader("User-Agent", "QuickshellMediaWidget/1.0");

        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (activeXhr === xhr) activeXhr = null;
                loading = false;

                if (xhr.status === 200) {
                    try {
                        const data = JSON.parse(xhr.responseText);
                        if (data.syncedLyrics) {
                            root.lines = parseLrc(data.syncedLyrics);
                            root.statusMessage = "";
                        } else if (data.plainLyrics) {
                            root.lines = data.plainLyrics.split("\n").map(t => ({ time: -1, text: t.trim() || " " }));
                            root.statusMessage = "";
                        } else {
                            root.statusMessage = "Instrumental / Sem letra";
                        }
                    } catch (e) {
                        console.warn("[Lyrics] Resposta inválida:", xhr.responseText.slice(0, 100));
                        root.statusMessage = "Erro ao ler resposta";
                    }
                } else if (xhr.status === 404) {
                    root.statusMessage = "Letra não encontrada";
                } else if (xhr.status !== 0) {
                    root.statusMessage = "Erro HTTP: " + xhr.status;
                }
            }
        };
        xhr.send();
    }

    function parseLrc(lrcText) {
        const regex = /\[(\d{2}):(\d{2}\.\d{2,3})\](.*)/;
        const result = [];
        for (let line of lrcText.split("\n")) {
            const match = line.match(regex);
            if (match) {
                const minutes = parseInt(match[1], 10);
                const seconds = parseFloat(match[2]);
                const text = match[3].trim();
                result.push({
                    time: minutes * 60 + seconds,
                    text: text === "" ? "♪" : text
                });
            }
        }
        return result;
    }
}
