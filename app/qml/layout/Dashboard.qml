import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

import "../components" as Components

Item {
    id: root
    anchors.fill: parent

    property int pageIndex: 0   // 0 Tasks, 1 History, 2 Stats

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Sidebar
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

                Rectangle { Layout.fillWidth: true; height: 1; color: "#1f2a44"; opacity: 0.9 }

                Button {
                    text: "Tasks"
                    Layout.fillWidth: true
                    highlighted: root.pageIndex === 0
                    onClicked: root.pageIndex = 0
                }

                Button {
                    text: "History"
                    Layout.fillWidth: true
                    highlighted: root.pageIndex === 1
                    onClicked: root.pageIndex = 1
                }

                Button {
                    text: "Stats"
                    Layout.fillWidth: true
                    highlighted: root.pageIndex === 2
                    onClicked: root.pageIndex = 2
                }

                Item { Layout.fillHeight: true }

                Rectangle { Layout.fillWidth: true; height: 1; color: "#1f2a44"; opacity: 0.9 }

                Text { text: "v1.0"; color: "#64748b"; font.pixelSize: 11 }
            }
        }

        // Main content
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
                            text: root.pageIndex === 0 ? "Tasks"
                                 : root.pageIndex === 1 ? "History"
                                 : "Stats"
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

                // Page container
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 14
                    color: "#0b1220"
                    border.color: "#1f2a44"

                    StackLayout {
                        id: stack
                        anchors.fill: parent
                        anchors.margins: 14
                        currentIndex: root.pageIndex

                        Components.TaskList { }
                        Components.HistoryView { }
                        Components.StatsView { }
                    }
                }
            }
        }
    }
}
