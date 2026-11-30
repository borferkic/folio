import QtQuick
import QtQuick.Layouts

// Copying, once it has taken a second: the file under way and the
// whole, each with how far it's got.
Rectangle {
    id: copying
    implicitHeight: bars.implicitHeight + 20
    readonly property var p: fileOps.progress
    color: Qt.alpha(theme.accent, 0.10)
    function size(n) { return Qt.locale().formattedDataSize(n || 0, 1, Locale.DataSizeSIFormat) }
    function part(done, all) { return all > 0 ? Math.min(1, done / all) : 0 }
    function time(s) {
        const two = n => String(n).padStart(2, "0")
        return (s >= 3600 ? Math.floor(s / 3600) + ":" + two(Math.floor(s / 60) % 60) : Math.floor(s / 60))
               + ":" + two(s % 60)
    }
    component Meter: ColumnLayout {
        id: meter
        property string label
        property real value
        spacing: 4
        RowLayout {
            FolioText {
                Layout.fillWidth: true
                text: meter.label
                textFormat: Text.PlainText
                color: theme.brightForeground
                elide: Text.ElideMiddle
            }
            FolioText { text: Math.floor(meter.value * 100) + "%"; color: theme.brightForeground }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Qt.alpha(theme.foreground, 0.15)
            Rectangle { width: parent.width * meter.value; height: parent.height; radius: 3; color: theme.accent }
        }
    }
    RowLayout {
        id: bars
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 24
        anchors.rightMargin: 12
        spacing: 16
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 8
            Meter {
                Layout.fillWidth: true
                label: qsTr("%1 — %2 of %3").arg(copying.p.name || "")
                       .arg(copying.size(copying.p.fileBytes)).arg(copying.size(copying.p.fileSize))
                value: copying.part(copying.p.fileBytes, copying.p.fileSize)
            }
            Meter {
                Layout.fillWidth: true
                label: qsTr("Total: %1 of %2 files · %3 of %4 · %5/s · %6 left")
                       .arg(copying.p.files || 0).arg(copying.p.totalFiles || 0)
                       .arg(copying.size(copying.p.bytes)).arg(copying.size(copying.p.totalBytes))
                       .arg(copying.size(copying.p.speed))
                       .arg(copying.p.seconds >= 0 ? copying.time(copying.p.seconds) : "—")
                value: copying.part(copying.p.bytes, copying.p.totalBytes)
            }
        }
        ColumnLayout {
            spacing: 6
            PlainButton {
                Layout.fillWidth: true
                focusPolicy: Qt.NoFocus
                implicitHeight: 28
                text: copying.p.paused ? qsTr("Resume") : qsTr("Pause")
                onClicked: fileOps.setPaused(!copying.p.paused)
            }
            PlainButton {
                Layout.fillWidth: true
                focusPolicy: Qt.NoFocus
                implicitHeight: 28
                text: qsTr("Cancel")
                onClicked: fileOps.cancel()
            }
        }
    }
}
