import QtQuick
import QtQuick.Effects
import org.kde.kirigami as Kirigami

// One cover on the "Jump back in" shelf. Left-click plays, right-click removes.
Item {
    id: tile

    required property var entry
    required property color accent
    required property string logo
    signal play(string uri)
    signal remove(string uri)
    signal preview(var entry, bool on)

    height: width
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Play " + entry.title + (entry.sub ? " by " + entry.sub : "")
    Accessible.onPressAction: tile.play(entry.uri)
    Keys.onReturnPressed: tile.play(entry.uri)
    Keys.onSpacePressed: tile.play(entry.uri)
    scale: mouse.containsMouse ? 1.08 : 1
    Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Rectangle { id: mask; anchors.fill: parent; radius: Kirigami.Units.cornerRadius * 1.6; visible: false; layer.enabled: true }
    Image {
        id: img
        anchors.fill: parent
        source: tile.entry.art || ""
        sourceSize.width: 128
        sourceSize.height: 128
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: GraphicsInfo.api === GraphicsInfo.Software
        layer.enabled: !visible
    }
    MultiEffect {
        anchors.fill: parent
        source: img
        maskEnabled: true
        maskSource: mask
        visible: !img.visible && img.status === Image.Ready
        brightness: mouse.containsMouse ? 0.06 : -0.08
    }
    Rectangle {
        anchors.fill: parent
        visible: img.status !== Image.Ready
        radius: mask.radius
        color: Qt.rgba(1, 1, 1, 0.06)
        border.color: Qt.rgba(1, 1, 1, 0.10)
        Image { anchors.centerIn: parent; source: tile.logo; width: parent.width * 0.54; height: width }
    }
    Rectangle {   // pinned marker
        visible: !!tile.entry.pinned
        width: 7; height: 7; radius: 3.5
        color: tile.accent
        border.color: "#171717"; border.width: 1.5
        anchors { right: parent.right; top: parent.top; margins: -2 }
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: mask.radius + 3
        color: "transparent"
        border.width: 2
        border.color: tile.accent
        visible: tile.activeFocus || mouse.containsMouse
    }
    Kirigami.Icon {   // play glyph on hover
        anchors.centerIn: parent
        width: parent.width * 0.38; height: width
        source: "media-playback-start"
        color: "white"
        isMask: true
        opacity: mouse.containsMouse ? 0.95 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onContainsMouseChanged: tile.preview(tile.entry, containsMouse)
        onClicked: mouse => mouse.button === Qt.RightButton ? tile.remove(tile.entry.uri) : tile.play(tile.entry.uri)
    }
}
