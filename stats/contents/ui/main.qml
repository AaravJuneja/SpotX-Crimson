pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    readonly property color accent: Kirigami.Theme.focusColor
    readonly property color fg: Kirigami.Theme.textColor
    readonly property color dim: Qt.tint(fg, "#49141117")
    readonly property color hot: "#FF8273"

    // Avoid polling the discrete GPU, which can keep it awake.
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 2000 }
    Sensors.Sensor { id: mem; sensorId: "memory/physical/usedPercent"; updateRateLimit: 2000 }
    Sensors.Sensor { id: temp; sensorId: "cpu/all/averageTemperature"; updateRateLimit: 2000 }
    // KSystemStats names filesystem sensors by UUID. Resolve / once per session.
    property string disk: "all"
    P5Support.DataSource {
        engine: "executable"
        connectedSources: ["findmnt -n -o UUID /"]
        onNewData: (source, data) => {
            disconnectSource(source);
            const uuid = (data.stdout || "").trim();
            if (/^[0-9a-f-]+$/i.test(uuid)) root.disk = uuid;
        }
    }
    Sensors.Sensor {
        id: free
        sensorId: "disk/" + root.disk + "/free"
        updateRateLimit: 30000
        onStatusChanged: if (status === Sensors.Sensor.Status.Error || status === Sensors.Sensor.Status.Removed) root.disk = "all"
    }
    Sensors.Sensor { id: total; sensorId: "disk/" + root.disk + "/total"; updateRateLimit: 30000 }

    component Stat: ColumnLayout {
        id: stat
        property string label
        property string value
        property real fraction: 0
        property color barColor: root.accent
        Layout.fillWidth: true
        spacing: Kirigami.Units.smallSpacing

        RowLayout {
            Layout.fillWidth: true
            PC3.Label {
                text: stat.label
                color: root.dim
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                font.weight: Font.Medium
            }
            Item { Layout.fillWidth: true }
            PC3.Label {
                text: stat.value
                color: root.fg
                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.15
                font.weight: Font.Medium
                font.features: { "tnum": 1 }
            }
        }
        Item {
            Layout.fillWidth: true
            implicitHeight: 3
            Rectangle { anchors.fill: parent; radius: 1.5; color: Qt.rgba(1, 1, 1, 0.16) }
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, stat.fraction))
                height: parent.height; radius: 1.5; color: stat.barColor
                Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: 400 } }
            }
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumWidth: Kirigami.Units.gridUnit * 10
        spacing: Kirigami.Units.largeSpacing

        Stat {
            label: "CPU"
            value: cpu.value != null ? Math.round(cpu.value) + "%" : "…"
            fraction: (cpu.value || 0) / 100
        }
        Stat {
            label: "Memory"
            value: mem.value != null ? Math.round(mem.value) + "%" : "…"
            fraction: (mem.value || 0) / 100
            barColor: fraction >= 0.90 ? root.hot : root.fg
        }
        Stat {
            label: "CPU temperature"
            value: temp.value != null ? Math.round(temp.value) + " °C" : "…"
            fraction: ((temp.value || 30) - 30) / 65          // 30-95 °C range
            barColor: (temp.value || 0) >= 85 ? root.hot : root.dim
        }
        Stat {
            label: root.disk === "all" ? "Disk free" : "Root free"
            value: free.value != null ? (free.value / 1073741824).toFixed(1) + " GiB" : "…"
            fraction: total.value > 0 && free.value != null ? free.value / total.value : 0
            barColor: fraction < 0.10 ? root.hot : root.accent
        }
    }
}
