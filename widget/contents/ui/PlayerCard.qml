pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts

Surface {
    id: card
    readonly property bool narrow: width < 440
    readonly property bool radio: session.release?.[0] === "Dawn FM"
    readonly property int deckHeight: Math.min(parent.height - 2 * pad, narrow ? 132 : 138)
    readonly property int lyricSpace: parent.height - deckHeight - 2 * pad
    readonly property bool hasLines: session.lyrics.length > 0 && lyricSpace >= 48
    height: deckHeight + 2 * pad + (hasLines ? Math.min(104, lyricSpace) : 0)

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.MiddleButton
        onClicked: card.session.player.PlayPause()
        onWheel: wheel => card.session.player.changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05, true)
    }

    Item {
        id: lines
        visible: card.hasLines
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: card.pad }
        height: Math.max(0, card.height - card.deckHeight - 2 * card.pad - 12)
        readonly property int current: {
            const list = card.session.lyrics;
            let i = -1;
            // Lead the fade during playback, but never highlight the opening line early.
            const lead = card.session.playing ? 300000 : 0;
            while (i + 1 < list.length && list[i + 1].time <= card.session.position + (i < 0 ? 0 : lead)) ++i;
            return i;
        }
        readonly property bool context: height >= 72
        property bool wrapped: false
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: 3
            Repeater {
                model: lines.visible ? 3 : 0
                delegate: Text {
                    id: line
                    required property int index
                    readonly property var entry: card.session.lyrics[lines.current + index - 1]
                    readonly property bool active: index === 1
                    visible: active || (lines.context && (!lines.wrapped || (index === 0 && lines.height >= 82)))
                    width: lines.width
                    textFormat: Text.PlainText
                    text: entry?.text || (active ? "♪" : "")
                    color: hover.hovered ? card.fg : active ? Qt.tint(card.session.accent, "#40ffffff") : "#aaa6af"
                    font.pixelSize: active ? (card.narrow ? 18 : 22) : 14
                    font.weight: active ? Font.DemiBold : Font.Normal
                    maximumLineCount: active && lines.height >= (card.narrow ? 46 : 60) ? 2 : 1
                    wrapMode: active ? Text.WordWrap : Text.NoWrap
                    onLineCountChanged: if (active) lines.wrapped = lineCount > 1
                    elide: Text.ElideRight
                    onTextChanged: if (active) reveal.restart()
                    NumberAnimation { id: reveal; target: line; property: "opacity"; from: 0.38; to: 1; duration: 260 }
                    HoverHandler { id: hover; enabled: tap.enabled; cursorShape: Qt.PointingHandCursor }
                    TapHandler {
                        id: tap
                        enabled: card.session.canSeek && !!line.entry?.text
                        onTapped: card.session.seek(line.entry.time)
                    }
                }
            }
        }
    }

    Item {
        id: art
        anchors { left: parent.left; bottom: parent.bottom; margins: card.pad }
        width: card.narrow ? Math.floor(card.width * 0.26) : card.deckHeight
        height: width
        anchors.bottomMargin: card.pad + (card.deckHeight - height) / 2
        // A small second decode lets the artwork bleed into the wallpaper.
        Image {
            id: halo
            anchors.centerIn: parent
            width: parent.width * 1.28
            height: width
            source: card.session.art
            sourceSize: Qt.size(40, 40)
            asynchronous: true
            visible: false
        }
        MultiEffect {
            anchors.fill: halo
            source: halo
            visible: GraphicsInfo.api !== GraphicsInfo.Software && halo.status === Image.Ready && cover.status === Image.Ready
            opacity: card.session.playing ? 0.48 : 0.25
            saturation: 0.25
            blurEnabled: true
            blur: 1
            blurMax: 64
            Behavior on opacity { NumberAnimation { duration: 300 } }
        }
        Image {
            id: cover
            anchors.fill: parent
            source: card.session.art
            sourceSize: Qt.size(300, 300)
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            opacity: card.session.playing ? 1 : 0.78
            Behavior on opacity { NumberAnimation { duration: 260 } }
        }
        Image {
            anchors.centerIn: parent
            width: parent.width * 0.58; height: width
            visible: cover.status !== Image.Ready
            source: card.session.logo
        }
        TapHandler { onTapped: card.session.openSpotify() }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
    }

    ColumnLayout {
        anchors { left: art.right; right: parent.right; bottom: parent.bottom; margins: card.pad }
        height: card.deckHeight
        spacing: 0
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 24
            spacing: 7
            Image {
                source: card.session.logo
                Layout.preferredHeight: 20
                Layout.preferredWidth: 20
            }
            Text {
                text: !card.session.title ? "SPOTIFY" : !card.session.playing ? "PAUSED"
                    : card.narrow ? "PLAYING" : "NOW PLAYING"
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1.4
                color: Qt.tint(card.session.accent, "#18ffffff")
            }
            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: card.radio ? "103.5 FM" : card.narrow ? "" : card.session.album
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: card.dim
                font.pixelSize: 12
                horizontalAlignment: Text.AlignRight
            }
            Control {
                readonly property bool pinned: card.session.pinned(card.session.uri)
                visible: !!card.session.uri
                label: pinned ? "Unpin from shelf" : "Pin to shelf"
                glyph: pinned ? "★" : "☆"
                ink: pinned ? card.session.accent : card.dim
                size: 26
                onClicked: card.session.togglePin()
            }
        }
        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: card.session.title || "Ready when you are"
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: card.narrow ? 19 : card.hasLines ? 20 : 23
            font.weight: Font.Bold
            color: card.fg
        }
        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            text: card.session.artist || "Choose a track in Spotify"
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: 15
            color: card.dim
        }
        Item {
            id: seek
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 16
            visible: card.session.duration > 0
            readonly property real fraction: Math.max(0, Math.min(1, mouse.pressed
                ? mouse.mouseX / width : card.session.position / card.session.duration))
            Rectangle {
                anchors.centerIn: parent
                width: parent.width
                height: 4
                radius: 2
                color: "#36ffffff"
                Rectangle {
                    width: parent.width * seek.fraction; height: parent.height
                    radius: 2
                    color: card.session.accent
                }
                Repeater {
                    model: card.radio ? 61 : 0
                    Rectangle {
                        required property int index
                        x: index * (seek.width - 1) / 60
                        y: 6; width: 1; height: index % 5 === 0 ? 5 : 2
                        color: card.session.accent
                        opacity: index % 5 === 0 ? 0.58 : 0.28
                    }
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: seek.fraction * seek.width - width / 2
                    width: mouse.containsMouse || mouse.pressed ? 11 : 0
                    height: width; radius: width / 2
                    color: card.fg
                    Behavior on width { NumberAnimation { duration: 120 } }
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                enabled: card.session.canSeek
                cursorShape: Qt.PointingHandCursor
                onReleased: event => card.session.seek(card.session.duration * event.x / width)
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: card.narrow ? 0 : 8
            component Clock: Text {
                required property real time
                readonly property int seconds: Math.max(0, Math.floor(time / 1e6))
                Layout.fillWidth: true
                Layout.preferredWidth: 40
                text: Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0")
                color: card.dim
                font.pixelSize: 12
                font.features: ({"tnum": 1})
                opacity: card.session.duration ? 1 : 0
            }
            Clock { time: seek.fraction * card.session.duration }
            Control {
                glyph: "media-skip-backward"
                label: "Previous track"
                enabled: !!card.session.player?.canGoPrevious
                onClicked: card.session.player.Previous()
            }
            Control {
                size: 36
                glyph: card.session.playing ? "media-playback-pause" : "media-playback-start"
                label: card.session.playing ? "Pause" : "Play"
                ink: "#0b0306"
                fill: card.session.accent
                enabled: card.session.playing ? !!card.session.player?.canPause : !!card.session.player?.canPlay
                onClicked: card.session.player.PlayPause()
            }
            Control {
                glyph: "media-skip-forward"
                label: "Next track"
                enabled: !!card.session.player?.canGoNext
                onClicked: card.session.player.Next()
            }
            Clock { time: card.session.duration; horizontalAlignment: Text.AlignRight }
        }
    }
}
