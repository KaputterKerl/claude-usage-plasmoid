import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    property real five: -1       // utilization %, -1 = unknown
    property real week: -1
    property string fiveReset: ""
    property string weekReset: ""
    property string error: ""

    readonly property string cmd: "python3 '" + Qt.resolvedUrl("../code/usage.py").toString().replace("file://", "") + "'"

    function color(v) { return v < 70 ? "#2ecc71" : v < 90 ? "#f39c12" : "#e74c3c" }
    function resetText(iso) {
        if (!iso) return ""
        const s = Math.max(0, (new Date(iso) - Date.now()) / 1000)
        const d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60)
        return i18n("resets in") + " " + (d > 0 ? d + "d " + h + "h" : h > 0 ? h + "h " + m + "m" : m + "m")
    }
    function refresh() { exec.connectSource(cmd) }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            try {
                const r = JSON.parse(data.stdout)
                root.error = r.error || ""
                if (r.five_hour) { root.five = r.five_hour.utilization; root.fiveReset = r.five_hour.resets_at || "" }
                if (r.seven_day) { root.week = r.seven_day.utilization; root.weekReset = r.seven_day.resets_at || "" }
            } catch (e) { root.error = "no data" }
        }
    }
    Timer {
        interval: Math.max(1, Plasmoid.configuration.refreshMin) * 60000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: root.refresh()
    }

    toolTipMainText: "Claude usage"
    toolTipSubText: loggedOut ? "" : error || ("5h: " + Math.round(five) + " %  " + resetText(fiveReset) + "\nWeek: " + Math.round(week) + " %  " + resetText(weekReset))

    component UsageBar: ColumnLayout {
        property string label
        property real value
        property string reset
        Layout.fillWidth: true
        spacing: 2
        RowLayout {
            Layout.fillWidth: true
            PC.Label { text: label; font.bold: true }
            Item { Layout.fillWidth: true }
            PC.Label { text: value < 0 ? "–" : Math.round(value) + " %"; color: value < 0 ? Kirigami.Theme.textColor : root.color(value) }
        }
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 8
            radius: 4
            color: Qt.alpha(Kirigami.Theme.textColor, 0.15)
            Rectangle {
                width: parent.width * Math.min(100, Math.max(0, value)) / 100
                height: parent.height
                radius: 4
                color: root.color(value)
            }
        }
        PC.Label {
            text: reset
            visible: reset !== ""
            font.pointSize: Kirigami.Theme.smallFont.pointSize
            opacity: 0.7
        }
    }

    readonly property bool loggedOut: error.indexOf("HTTP 401") === 0
    Plasmoid.status: loggedOut ? PlasmaCore.Types.HiddenStatus : PlasmaCore.Types.ActiveStatus

    compactRepresentation: MouseArea {
        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        Layout.minimumWidth: root.loggedOut ? 0 : (vertical ? 0 : 100)
        Layout.preferredWidth: root.loggedOut ? 0 : (vertical ? 0 : 110)
        Layout.maximumWidth: root.loggedOut ? 0 : -1
        visible: !root.loggedOut
        onClicked: root.expanded = !root.expanded
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 2
            spacing: 3
            Repeater {
                model: [{ l: "5h", v: root.five }, { l: "W", v: root.week }]
                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4
                    PC.Label { text: modelData.l; font.pixelSize: 10; opacity: 0.8 }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 6
                        radius: 3
                        color: Qt.alpha(Kirigami.Theme.textColor, 0.15)
                        Rectangle {
                            width: parent.width * Math.min(100, Math.max(0, modelData.v)) / 100
                            height: parent.height
                            radius: 3
                            color: root.color(modelData.v)
                        }
                    }
                    PC.Label { text: modelData.v < 0 ? "–" : Math.round(modelData.v) + "%"; font.pixelSize: 10; Layout.minimumWidth: 24; horizontalAlignment: Text.AlignRight }
                }
            }
        }
    }

    fullRepresentation: MouseArea {
        Layout.minimumWidth: 180
        Layout.minimumHeight: 70
        Layout.preferredWidth: 220
        onClicked: root.refresh()
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 6
            spacing: 8
            UsageBar { label: "5 h"; value: root.five; reset: root.resetText(root.fiveReset) }
            UsageBar { label: i18n("Week"); value: root.week; reset: root.resetText(root.weekReset) }
            PC.Label {
                visible: root.error !== "" && !root.loggedOut
                text: root.error
                color: Kirigami.Theme.negativeTextColor
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
        }
    }
}
