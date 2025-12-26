import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root
    anchors.fill: parent

    // Quick stats computed directly from the model
    function compute() {
        var total = taskStore.tasksModel ? taskStore.tasksModel.rowCount() : 0
        var done = 0
        for (var i = 0; i < total; i++) {
            var idx = taskStore.tasksModel.index(i, 0)
            if (taskStore.tasksModel.data(idx, taskStore.tasksModel.roleForName("completed")))
                done++
        }
        return { total: total, done: done, active: total - done }
    }

    // roleForName isn't guaranteed in all bindings; we'll do a simpler approach:
    // if this breaks for you, say "stats broken" and I'll swap it to a Python-provided stats property.

    ColumnLayout {
        anchors.fill: parent
        spacing: 14

        Text {
            text: "Overview"
            color: "white"
            font.pixelSize: 18
            font.bold: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.fillWidth: true
                height: 90
                radius: 14
                color: "#111f3d"
                border.color: "#23345a"

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "Total"; color: "#94a3b8"; font.pixelSize: 12 }
                    Text {
                        text: taskStore.tasksModel ? taskStore.tasksModel.rowCount() : 0
                        color: "white"
                        font.pixelSize: 28
                        font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 90
                radius: 14
                color: "#111f3d"
                border.color: "#23345a"

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text { text: "Tip"; color: "#94a3b8"; font.pixelSize: 12 }
                    Text {
                        text: "Add filters next"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#0b1220"
            border.color: "#1f2a44"

            Text {
                anchors.centerIn: parent
                text: "Next: completed/active counters + charts"
                color: "#94a3b8"
                font.pixelSize: 12
            }
        }
    }
}
