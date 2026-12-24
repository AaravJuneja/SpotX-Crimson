import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

PC3.ToolButton {
    id: button
    required property string label
    required property string glyph
    property color ink: "#fffafd"
    property color fill: "transparent"
    property int size: 32
    implicitWidth: size
    implicitHeight: size
    padding: 0
    Accessible.name: label
    PC3.ToolTip.text: label
    PC3.ToolTip.visible: hovered
    opacity: enabled ? 1 : 0.4
    scale: down ? 0.93 : hovered ? 1.07 : 1
    Behavior on scale { NumberAnimation { duration: 120 } }
    background: Rectangle {
        radius: width / 2
        color: button.hovered ? Qt.tint(button.fill, "#22ffffff") : button.fill
        border.color: button.visualFocus ? "white" : "transparent"
    }
    contentItem: Item {
        Text {
            anchors.centerIn: parent
            visible: button.glyph.length === 1
            text: visible ? button.glyph : ""
            font.pixelSize: button.size * 0.74
            color: button.ink
        }
        Kirigami.Icon {
            Kirigami.Theme.inherit: false
            Kirigami.Theme.textColor: button.ink
            anchors.centerIn: parent
            width: button.size * 0.56; height: width
            visible: button.glyph.length > 1
            source: visible ? button.glyph : ""
            isMask: true
            color: button.ink
        }
    }
}
