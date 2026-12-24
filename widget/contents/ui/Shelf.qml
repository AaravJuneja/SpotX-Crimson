pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC3

Surface {
    id: shelf
    property var hovered: null
    property bool adding: false
    readonly property int count: session.shelf.length
    readonly property int gap: width < 440 ? 7 : 12
    readonly property int tileSize: Math.min(76, parent.height - pad * 2 - 78,
        Math.floor((width - pad * 2 + gap) / Math.max(1, count)) - gap)
    height: pad * 2 + 78 + (count ? tileSize : 0)

    Column {
        anchors { fill: parent; margins: shelf.pad }
        spacing: 8
        RowLayout {
            width: parent.width
            height: 32
            spacing: 8
            Image {
                source: shelf.session.logo
                Layout.preferredWidth: 26; Layout.preferredHeight: 26
            }
            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: shelf.session.pendingUri ? "Opening Spotify…" : shelf.count ? "Jump back in" : "Crimson Now Playing"
                font.pixelSize: 18
                font.weight: Font.DemiBold
                elide: Text.ElideRight
                color: shelf.fg
            }
            Control {
                label: shelf.adding ? "Cancel" : "Pin a Spotify link"
                glyph: shelf.adding ? "window-close" : "list-add"
                onClicked: {
                    shelf.adding = !shelf.adding;
                    if (shelf.adding) field.forceActiveFocus();
                }
            }
            Control {
                label: "Open Spotify"
                glyph: "external-link-symbolic"
                ink: "#0b0306"
                fill: shelf.session.accent
                onClicked: shelf.session.openSpotify()
            }
        }
        Row {
            visible: shelf.count > 0
            spacing: shelf.gap
            Repeater {
                model: shelf.session.shelf
                delegate: Tile {
                    required property var modelData
                    width: shelf.tileSize
                    entry: modelData
                    accent: shelf.session.accent
                    logo: shelf.session.logo
                    onPlay: uri => shelf.session.openLink(uri)
                    onRemove: uri => { shelf.hovered = null; shelf.session.remove(uri); }
                    onPreview: (entry, on) => shelf.hovered = on ? entry : null
                }
            }
        }
        Text {
            visible: !shelf.adding
            width: parent.width; height: 30
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            textFormat: Text.PlainText
            font.pixelSize: 13
            color: shelf.hovered ? shelf.fg : shelf.dim
            text: shelf.hovered ? [shelf.hovered.title, shelf.hovered.sub].filter(Boolean).join("  ·  ")
                : shelf.count ? "Click to play  ·  Right-click to remove" : "Open Spotify or use + to pin a link"
        }
        PC3.TextField {
            id: field
            width: parent.width; height: 30
            visible: shelf.adding
            placeholderText: "Paste a Spotify link and press Enter"
            onAccepted: {
                if (shelf.session.pinLink(text)) { clear(); shelf.adding = false; }
                else selectAll();
            }
            Keys.onEscapePressed: { clear(); shelf.adding = false; }
        }
    }
}
