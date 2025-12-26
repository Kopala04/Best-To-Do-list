import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

Item {
    id: root
    anchors.fill: parent

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // =========================
        // Sidebar
        // =========================
        Rectangle {
            Layout.preferredWidth: 230
            Layout.fillHeight: true
            color: "#0f172a"
            border.color: "#1f2a44"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 14

                Text {
                    text: "Todo Pro"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Text {
                    text: "Desktop • Python • QML"
                    color: "#94a3b8"
                    font.pixelSize: 11
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#1f2a44"
                    opacity: 0.9
                }

                Button {
                    text: "Tasks"
                    Layout.fillWidth: true
                    highlighted: true
                }

                Button {
                    text: "History"
                    Layout.fillWidth: true
                }

                Button {
                    text: "Stats"
                    Layout.fillWidth: true
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: "#1f2a44"
                    opacity: 0.9
                }

                Text {
                    text: "v1.0"
                    color: "#64748b"
                    font.pixelSize: 11
                }
            }
        }

        // =========================
        // Main Content Area
        // =========================
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#020617"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // Top bar
                Rectangle {
                    Layout.fillWidth: true
                    height: 56
                    radius: 14
                    color: "#0b1220"
                    border.color: "#1f2a44"

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 14

                        Text {
                            text: "Tasks"
                            color: "white"
                            font.pixelSize: 18
                            font.bold: true
                        }

                        Item { Layout.fillWidth: true }

                        Button {
                            text: "Undo"
                            onClicked: taskStore.undo()
                        }
                    }
                }

                // Content slot (placeholder for now)
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 14
                    color: "#0b1220"
                    border.color: "#1f2a44"

                    Column {
                        anchors.centerIn: parent
                        spacing: 10

                        Text {
                            text: "Dashboard template loaded ✅"
                            color: "white"
                            font.pixelSize: 18
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                        }

                        Text {
                            text: "Next: we plug TaskList.qml into this content area."
                            color: "#94a3b8"
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                }
            }
        }
    }
}
