import QtQuick
import QtQuick.Layouts
import QtCore
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.mpris as Mpris
import org.kde.plasma.plasma5support as P5Support
import "Assets.js" as Assets
import "Release.js" as Release

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    property var player: null
    readonly property bool playing: player?.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string title: player?.track || ""
    readonly property string artist: player?.artist || ""
    readonly property string album: player?.album || ""
    readonly property string art: player?.artUrl || ""
    readonly property real duration: player?.length || 0
    readonly property bool canSeek: !!player?.canSeek && duration > 0
    property real position: 0 // MPRIS uses microseconds.
    property string uri: ""
    readonly property var release: Release.match(Assets.albums, album, artist, title, uri)
    property color accent: release ? release[1] : "#ff354d"
    property color shade: release ? release[2] : "#650819"
    Behavior on accent { ColorAnimation { duration: 560 } }
    Behavior on shade { ColorAnimation { duration: 720 } }
    readonly property string logo: "data:image/svg+xml," + encodeURIComponent(Assets.logo
        .replace(/#(?:ff5364|fb163c|ff334c)/g, release ? release[1] : "#ff354d")
        .replace("#ac001d", release ? release[2] : "#650819"))

    // Keep Spotify selected when a browser or another MPRIS player takes focus.
    Mpris.Mpris2Model { id: players }
    Instantiator {
        id: finder
        model: players
        delegate: QtObject {
            readonly property var spotify: !model.isMultiplexer &&
                (/spotify/i.test(model.desktopEntry) || /spotify/i.test(model.identity)) ? model.container : null
            onSpotifyChanged: Qt.callLater(root.refresh)
        }
        onObjectAdded: Qt.callLater(root.refresh)
        onObjectRemoved: Qt.callLater(root.refresh)
    }
    function refresh() {
        for (let i = 0; i < finder.count; ++i) {
            const candidate = finder.objectAt(i)?.spotify;
            if (candidate) { player = candidate; return; }
        }
        player = null;
    }
    onPlayerChanged: player?.updatePosition()
    onPlayingChanged: {
        if (playing) pendingUri = "";
        else player?.updatePosition();
    }
    Connections {
        target: root.player
        function onPositionChanged() { root.position = root.player.position; }
    }
    Timer {
        interval: 250; repeat: true; running: root.playing
        onTriggered: root.position = Math.min(root.duration, root.position + 250000 * root.player.rate)
    }
    Timer {
        interval: 3000; repeat: true; running: root.playing
        onTriggered: root.player.updatePosition()
    }
    function seek(time) {
        if (!canSeek) return;
        const target = Math.max(0, Math.min(duration - 1e6, time));
        player.Seek(Math.round(target - position));
        position = target;
    }

    // Keep the Ember configuration keys and cache so existing shelves survive upgrades.
    property var pins: Release.loadShelf(Plasmoid.configuration.Pins)
    property var history: Release.loadShelf(Plasmoid.configuration.History)
    function savePins(items) {
        pins = items.slice(0, 7);
        Plasmoid.configuration.Pins = JSON.stringify(pins);
    }
    function saveHistory(items) {
        history = items.slice(0, 12);
        Plasmoid.configuration.History = JSON.stringify(history);
    }
    function pinned(link) { return pins.some(item => item.uri === link); }
    readonly property var shelf: pins.map(item => Object.assign({}, item, {pinned: true}))
        .concat(history.filter(item => !pinned(item.uri))).slice(0, 7)
    function togglePin() {
        if (pinned(uri)) savePins(pins.filter(item => item.uri !== uri));
        else if (uri) {
            const item = Release.currentPin(history, uri, title, artist);
            savePins([item].concat(pins));
            if (!item.art) cacheArt(uri, art);
        }
    }
    function remove(link) {
        savePins(pins.filter(item => item.uri !== link));
        saveHistory(history.filter(item => item.uri !== link));
    }

    property var callbacks: ({})
    function run(command, callback) {
        if (callbacks[command]) { callbacks[command].push(callback); return; }
        callbacks[command] = [callback];
        exec.connectSource(command);
    }
    P5Support.DataSource {
        id: exec
        engine: "executable"
        onNewData: (source, data) => {
            const queued = root.callbacks[source];
            delete root.callbacks[source];
            disconnectSource(source);
            for (const callback of queued) callback(data["exit code"], data.stdout || "");
        }
    }
    function cacheArt(link, url) {
        const id = link.split(":")[2];
        if (!/^[A-Za-z0-9]{22}$/.test(id) || !Release.coverUrl(url)) return;
        const file = StandardPaths.writableLocation(StandardPaths.GenericCacheLocation) + "/ember-nowplaying/" + id + ".jpg";
        const command = 'dir="${XDG_CACHE_HOME:-$HOME/.cache}/ember-nowplaying"; file="$dir/' + id + '.jpg"; '
            + 'mkdir -p "$dir" && { test -s "$file" || curl -fsS --max-time 15 --remove-on-error -o "$file" ' + url + '; }';
        run(command, code => {
            if (code !== 0) return;
            const update = item => item.uri === link ? Object.assign({}, item, {art: file}) : item;
            if (root.pinned(link)) root.savePins(root.pins.map(update));
            root.saveHistory(root.history.map(update));
        });
    }

    // A title alone doesn't identify the recording. Ignore late callbacks after a skip.
    readonly property string trackKey: JSON.stringify([title, artist, album, art, duration])
    onTrackKeyChanged: {
        uri = "";
        lyrics = [];
        position = player?.position || 0;
        trackUpdate.restart();
    }
    Timer {
        id: trackUpdate
        interval: 350
        onTriggered: {
            if (!root.title) return;
            root.player.updatePosition();
            root.rememberTrack(root.trackKey);
            if (root.showLyrics) root.fetchLyrics(root.trackKey);
        }
    }
    function rememberTrack(key) {
        // Plasma's player container doesn't expose the Spotify URL used by the shelf.
        run("busctl --user --json=short get-property org.mpris.MediaPlayer2.spotify /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player Metadata",
            (code, out) => {
                if (code !== 0 || key !== root.trackKey) return;
                let metadata;
                try { metadata = JSON.parse(out).data; } catch (error) { return; }
                const trackId = metadata["mpris:trackid"]?.data?.split("/track/")[1];
                const link = Release.spotifyUri(metadata["xesam:url"]?.data || "") ||
                    Release.spotifyUri("spotify:track:" + trackId);
                if (!link || metadata["xesam:title"]?.data !== root.title) return;
                const entry = {uri: link, title: root.title, sub: root.artist, art: ""};
                root.saveHistory([entry].concat(root.history.filter(item => item.uri !== link)));
                root.uri = link;
                root.cacheArt(link, root.art);
            });
    }

    function request(url, callback) {
        const xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            let result = null;
            if (xhr.status === 200) {
                try { result = JSON.parse(xhr.responseText); } catch (error) { /* missing metadata */ }
            }
            callback(result);
        };
        xhr.send();
    }
    function pinLink(text) {
        const link = Release.spotifyUri(text);
        if (!link) return false;
        const [, type, id] = link.split(":");
        const label = type[0].toUpperCase() + type.slice(1);
        request("https://open.spotify.com/oembed?url=" + encodeURIComponent(`https://open.spotify.com/${type}/${id}`), data => {
            const entry = {uri: link, title: data?.title || label, sub: label, art: ""};
            root.savePins([entry].concat(root.pins.filter(item => item.uri !== link)));
            root.cacheArt(link, data?.thumbnail_url || "");
        });
        return true;
    }

    readonly property bool showLyrics: Plasmoid.configuration.ShowLyrics
    property var lyrics: []
    onShowLyricsChanged: {
        if (!showLyrics) lyrics = [];
        else if (title && !trackUpdate.running) fetchLyrics(trackKey);
    }
    function fetchLyrics(key) {
        const query = "track_name=" + encodeURIComponent(title) + "&artist_name=" + encodeURIComponent(artist);
        const url = "https://lrclib.net/api/";
        const current = () => root.showLyrics && key === root.trackKey;
        const seconds = Math.round(duration / 1e6);
        request(url + "get?" + query + "&album_name=" + encodeURIComponent(album) + "&duration=" + seconds, data => {
            if (!current() || data?.instrumental) return;
            if (data?.syncedLyrics) { root.lyrics = Release.parseLyrics(data.syncedLyrics); return; }
            request(url + "search?" + query, hits => {
                if (!current() || !Array.isArray(hits)) return;
                const hit = hits.find(row => row.syncedLyrics && Math.abs(row.duration - seconds) <= 2);
                if (hit) root.lyrics = Release.parseLyrics(hit.syncedLyrics);
            });
        });
    }

    function openSpotify() {
        if (player?.canRaise) player.Raise();
        else Qt.openUrlExternally("spotify:");
    }
    property string pendingUri: ""
    property int attempts: 0
    function openLink(link) {
        if (!Release.spotifyUri(link)) return;
        if (player) { player.OpenUri(link); return; }
        attempts = 0;
        pendingUri = link;
        if (!Qt.openUrlExternally(link)) pendingUri = "";
        timeout.restart();
    }
    Timer { id: timeout; interval: 60000; onTriggered: root.pendingUri = "" }
    // The service can appear before Spotify accepts OpenUri during a cold start.
    Timer {
        running: !!root.player && !!root.pendingUri && !root.playing
        repeat: true
        interval: root.attempts ? 5000 : 2500
        onTriggered: {
            root.player.OpenUri(root.pendingUri);
            if (++root.attempts >= 3) root.pendingUri = "";
        }
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: "Show synced lyrics (LRCLIB)"
            icon.name: "view-media-lyrics"
            checkable: true
            checked: root.showLyrics
            onTriggered: Plasmoid.configuration.ShowLyrics = checked
        },
        PlasmaCore.Action {
            text: "Clear recently played"
            icon.name: "edit-clear-history"
            onTriggered: root.saveHistory([])
        }
    ]

    fullRepresentation: Item {
        Layout.preferredWidth: 624
        Layout.preferredHeight: 272
        Layout.minimumWidth: 328
        Layout.minimumHeight: 156
        width: 624
        height: 272

        Loader {
            anchors.fill: parent
            sourceComponent: root.player ? nowPlaying : jumpBackIn
        }
        Component { id: nowPlaying; Item { PlayerCard { session: root } } }
        Component { id: jumpBackIn; Item { Shelf { session: root } } }
    }
}
