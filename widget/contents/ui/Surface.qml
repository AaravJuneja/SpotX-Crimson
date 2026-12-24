import QtQuick

Item {
    required property var session
    readonly property color fg: "#fffafd"
    readonly property color dim: "#c5c1c7"
    readonly property int pad: width < 420 ? 12 : 16
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
}
